import '../entities/visit.dart';
import '../repositories/visit_repository.dart';

class WatchVisitsUseCase {
  const WatchVisitsUseCase(this._repository);
  final VisitRepository _repository;

  Stream<List<Visit>> call(String agentId) => _repository.watchVisits(agentId);
}

class SaveVisitUseCase {
  const SaveVisitUseCase(this._repository);
  final VisitRepository _repository;

  Future<Visit> call(Visit visit) => _repository.saveVisit(visit);
}

class DeleteVisitUseCase {
  const DeleteVisitUseCase(this._repository);
  final VisitRepository _repository;

  Future<void> call({required String agentId, required String visitId}) =>
      _repository.deleteVisit(agentId: agentId, visitId: visitId);
}

class SyncVisitUseCase {
  const SyncVisitUseCase(this._repository);
  final VisitRepository _repository;

  Future<Visit> call({
    required String agentId,
    required String visitId,
    bool force = false,
  }) => _repository.syncVisit(agentId: agentId, visitId: visitId, force: force);
}

class SyncPendingVisitsUseCase {
  const SyncPendingVisitsUseCase(this._repository);
  final VisitRepository _repository;

  Future<int> call(String agentId, {bool force = false}) =>
      _repository.syncPendingVisits(agentId, force: force);
}

class GetPendingCountUseCase {
  const GetPendingCountUseCase(this._repository);
  final VisitRepository _repository;

  Future<int> call(String agentId) => _repository.getPendingCount(agentId);
}

class GetQueueSummaryUseCase {
  const GetQueueSummaryUseCase(this._repository);
  final VisitRepository _repository;

  Future<AgentQueueSummary> call(String agentId) =>
      _repository.getQueueSummary(agentId);
}

class PullAndMergeRemoteUseCase {
  const PullAndMergeRemoteUseCase(this._repository);
  final VisitRepository _repository;

  Future<int> call(String agentId) => _repository.pullAndMergeRemote(agentId);
}
