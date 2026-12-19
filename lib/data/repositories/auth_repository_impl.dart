import '../../core/constants/app_constants.dart';
import '../../domain/entities/agent.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_session_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._sessionDataSource);

  final LocalSessionDataSource _sessionDataSource;

  @override
  List<Agent> getAvailableAgents() => AppConstants.presetAgents;

  @override
  Future<Agent?> getActiveAgent() async {
    final id = _sessionDataSource.getActiveAgentId();
    if (id == null || id.isEmpty) return null;
    for (final agent in AppConstants.presetAgents) {
      if (agent.id == id) return agent;
    }
    return null;
  }

  @override
  Future<void> login(Agent agent) async {
    await _sessionDataSource.setActiveAgentId(agent.id);
  }

  @override
  Future<void> logout() async {
    // Only clears active agent pointer; offline queues remain untouched.
    await _sessionDataSource.clearActiveAgentId();
  }
}
