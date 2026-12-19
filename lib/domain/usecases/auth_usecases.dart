import '../entities/agent.dart';
import '../repositories/auth_repository.dart';

class GetAvailableAgentsUseCase {
  const GetAvailableAgentsUseCase(this._repository);
  final AuthRepository _repository;

  List<Agent> call() => _repository.getAvailableAgents();
}

class GetActiveAgentUseCase {
  const GetActiveAgentUseCase(this._repository);
  final AuthRepository _repository;

  Future<Agent?> call() => _repository.getActiveAgent();
}

class LoginAgentUseCase {
  const LoginAgentUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call(Agent agent) => _repository.login(agent);
}

class LogoutAgentUseCase {
  const LogoutAgentUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}
