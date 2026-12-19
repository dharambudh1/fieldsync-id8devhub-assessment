import 'dart:async';

import 'package:get/get.dart';

import '../../domain/entities/agent.dart';
import '../../domain/repositories/visit_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/visit_usecases.dart';
import '../routes/app_routes.dart';

/// Manages persisted agent session switching and per-agent queue counters
/// (tracking both pending and failed counts separately for clear visibility).
class AuthController extends GetxController {
  AuthController({
    required this._getAvailableAgents,
    required this._getActiveAgent,
    required this._loginAgent,
    required this._logoutAgent,
    required this._getQueueSummary,
  });

  final GetAvailableAgentsUseCase _getAvailableAgents;
  final GetActiveAgentUseCase _getActiveAgent;
  final LoginAgentUseCase _loginAgent;
  final LogoutAgentUseCase _logoutAgent;
  final GetQueueSummaryUseCase _getQueueSummary;

  final RxList<Agent> agents = <Agent>[].obs;
  final Rxn<Agent> activeAgent = Rxn<Agent>();
  final RxMap<String, AgentQueueSummary> queueSummaries =
      <String, AgentQueueSummary>{}.obs;
  final RxBool isBootstrapping = true.obs;

  @override
  void onInit() {
    super.onInit();
    agents.assignAll(_getAvailableAgents());
    unawaited(_restoreSession());
  }

  Future<void> _restoreSession() async {
    final saved = await _getActiveAgent();
    activeAgent.value = saved;
    await refreshPendingCounts();
    isBootstrapping.value = false;
  }

  /// Refreshes per-agent pending & failed counts shown on the agent picker.
  Future<void> refreshPendingCounts() async {
    final summaries = <String, AgentQueueSummary>{};
    for (final agent in agents) {
      summaries[agent.id] = await _getQueueSummary(agent.id);
    }
    queueSummaries.assignAll(summaries);
  }

  Future<void> login(Agent agent) async {
    await _loginAgent(agent);
    activeAgent.value = agent;
    await refreshPendingCounts();
    await Get.offAllNamed<void>(AppRoutes.visits);
  }

  /// Clears only the active session pointer so offline queues remain intact.
  Future<void> logout() async {
    await _logoutAgent();
    activeAgent.value = null;
    await refreshPendingCounts();
    await Get.offAllNamed<void>(AppRoutes.login);
  }
}
