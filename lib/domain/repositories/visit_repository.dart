import '../entities/visit.dart';

/// Lightweight pending/failed counters for an agent's offline sync queue.
typedef AgentQueueSummary = ({int pending, int failed});

abstract class VisitRepository {
  /// Returns true when real Firebase Firestore is initialized and active.
  bool get isRemoteConfigured;

  /// Reactive stream of ALL non-deleted visits for [agentId].
  Stream<List<Visit>> watchVisits(String agentId);

  /// Current snapshot of visits (optionally including soft-deleted tombstones).
  Future<List<Visit>> getAllVisits(
    String agentId, {
    bool includeDeleted = false,
  });

  /// Count of pending/failed visits for [agentId].
  Future<int> getPendingCount(String agentId);

  /// Returns separate `pending` and `failed` counts for [agentId].
  Future<AgentQueueSummary> getQueueSummary(String agentId);

  /// Persists locally first, then queues Firestore sync.
  Future<Visit> saveVisit(Visit visit);

  /// Marks a visit as soft-deleted locally and queues the tombstone for sync.
  Future<void> deleteVisit({required String agentId, required String visitId});

  /// Attempts to sync a single visit with exponential backoff on failure.
  Future<Visit> syncVisit({
    required String agentId,
    required String visitId,
    bool force = false,
  });

  /// Attempts to sync all pending/failed visits for [agentId].
  Future<int> syncPendingVisits(String agentId, {bool force = false});

  /// Pulls remote visits and merges them into the local outbox using
  /// Last-Write-Wins + tombstone conflict resolution.
  Future<int> pullAndMergeRemote(String agentId);
}
