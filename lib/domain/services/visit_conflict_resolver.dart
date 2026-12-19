import '../entities/visit.dart';

/// Outcome of reconciling a local [Visit] with a remote server [Visit].
enum MergeDecision {
  /// Local copy wins (unsynced local change is newer or tied with remote).
  keepLocal,

  /// Remote copy wins (remote is newer or local has no unsynced changes).
  acceptRemote,
}

/// Pure-Dart Last-Write-Wins (LWW) + tombstone-aware conflict resolver.
///
/// Rules:
/// 1. If only remote exists, accept it (unless it's a deleted tombstone that
///    we don't need to show — we still store it to prevent resurrection).
/// 2. If local has NO unsynced edits and remote is newer or equal, accept remote.
/// 3. If both have edits, compare `updatedAt` timestamps (UTC-normalized).
/// 4. On exact timestamp ties, prefer delete tombstones over live records so
///    deletions do not resurrect, and otherwise prefer unsynced local writes.
class VisitConflictResolver {
  const VisitConflictResolver();

  MergeDecision resolve({required Visit local, required Visit remote}) {
    final localTime = local.updatedAt.toUtc();
    final remoteTime = remote.updatedAt.toUtc();

    // If local is cleanly synced, any strictly newer remote update wins.
    if (!local.needsSync) {
      return remoteTime.isAfter(localTime)
          ? MergeDecision.acceptRemote
          : MergeDecision.keepLocal;
    }

    if (remoteTime.isAfter(localTime)) {
      return MergeDecision.acceptRemote;
    }
    if (localTime.isAfter(remoteTime)) {
      return MergeDecision.keepLocal;
    }

    // Exact timestamp tie: delete tombstone wins to avoid ghost resurrection.
    if (remote.isDeleted && !local.isDeleted) {
      return MergeDecision.acceptRemote;
    }
    return MergeDecision.keepLocal;
  }

  /// Merges a remote snapshot into [local], preserving device-only
  /// `localPhotoPaths` when remote carries the same visit ID.
  Visit merge({required Visit local, required Visit remote}) {
    final decision = resolve(local: local, remote: remote);
    if (decision == MergeDecision.keepLocal) return local;

    return remote.copyWith(
      localPhotoPaths: local.localPhotoPaths.isNotEmpty
          ? local.localPhotoPaths
          : remote.localPhotoPaths,
      remotePhotoUrls: remote.remotePhotoUrls.isNotEmpty
          ? remote.remotePhotoUrls
          : local.remotePhotoUrls,
    );
  }
}
