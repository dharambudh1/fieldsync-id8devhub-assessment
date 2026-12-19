import '../entities/agent.dart';

abstract class AuthRepository {
  List<Agent> getAvailableAgents();

  Future<Agent?> getActiveAgent();

  Future<void> login(Agent agent);

  /// Clears only the active agent session key.
  /// Must NEVER clear offline visit queues, local photos, or Firestore cache.
  Future<void> logout();
}
