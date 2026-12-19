import 'dart:async';
import 'dart:math';

import '../../core/network/network_mode.dart';
import '../../core/network/retry_policy.dart';
import '../../domain/entities/visit.dart';
import '../../domain/entities/visit_enums.dart';
import '../datasources/local_outbox_datasource.dart';
import '../models/visit_model.dart';
import 'visit_sync_scheduler.dart';

/// Builds updated [VisitModel] snapshots for each sync lifecycle transition.
class VisitSyncStateHelper {
  VisitSyncStateHelper({required this._retryPolicy, Random? random})
    : _random = random ?? Random();

  final RetryPolicy _retryPolicy;
  final Random _random;

  VisitModel toPendingSave(Visit visit) {
    final hasPhotos = visit.localPhotoPaths.isNotEmpty;
    final pendingUpload =
        hasPhotos &&
        visit.remotePhotoUrls.length < visit.localPhotoPaths.length;
    return VisitModel.fromEntity(
      visit.copyWith(
        updatedAt: DateTime.now(),
        syncStatus: SyncStatus.pending,
        photoSyncStatus: pendingUpload
            ? PhotoSyncStatus.pending
            : (hasPhotos ? PhotoSyncStatus.synced : PhotoSyncStatus.none),
        retryCount: 0,
        clearLastError: true,
        clearNextRetryAt: true,
      ),
    );
  }

  VisitModel toTombstone(VisitModel existing) => VisitModel.fromEntity(
    existing.copyWith(
      isDeleted: true,
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
      retryCount: 0,
      clearLastError: true,
      clearNextRetryAt: true,
    ),
  );

  VisitModel toSyncing(VisitModel existing) => VisitModel.fromEntity(
    existing.copyWith(
      syncStatus: SyncStatus.syncing,
      photoSyncStatus:
          existing.hasPhoto &&
              existing.photoSyncStatus != PhotoSyncStatus.synced
          ? PhotoSyncStatus.uploading
          : existing.photoSyncStatus,
      clearLastError: true,
    ),
  );

  VisitModel toSynced(VisitModel syncing, List<String> remotePhotoUrls) =>
      VisitModel.fromEntity(
        syncing.copyWith(
          remotePhotoUrls: remotePhotoUrls,
          syncStatus: SyncStatus.synced,
          photoSyncStatus: syncing.hasPhoto
              ? PhotoSyncStatus.synced
              : PhotoSyncStatus.none,
          retryCount: 0,
          clearLastError: true,
          clearNextRetryAt: true,
        ),
      );

  Future<bool> canTransmit({
    required NetworkMode mode,
    required Future<bool> Function() checkReal,
  }) async => switch (mode) {
    NetworkMode.offline => false,
    NetworkMode.online => true,
    NetworkMode.flaky => _random.nextBool(),
    NetworkMode.auto => await checkReal(),
  };

  Future<VisitModel> recordFailure({
    required LocalOutboxDataSource outbox,
    required VisitSyncScheduler scheduler,
    required VisitModel existing,
    required Object error,
    required void Function(String agentId) emit,
    required Future<Visit> Function(String agentId, String visitId) retryCall,
  }) async {
    final attempts = existing.retryCount + 1;
    final canRetry = _retryPolicy.shouldRetry(attempts);
    final delay = _retryPolicy.delayForAttempt(existing.retryCount);
    final failed = VisitModel.fromEntity(
      existing.copyWith(
        syncStatus: SyncStatus.failed,
        photoSyncStatus:
            existing.hasPhoto &&
                existing.photoSyncStatus != PhotoSyncStatus.synced
            ? PhotoSyncStatus.failed
            : existing.photoSyncStatus,
        retryCount: attempts,
        lastError: error.toString().replaceFirst('Exception: ', ''),
        nextRetryAt: canRetry ? DateTime.now().add(delay) : null,
        clearNextRetryAt: !canRetry,
      ),
    );
    await outbox.upsertVisit(failed);
    emit(existing.agentId);
    if (canRetry) {
      scheduler.schedule(
        agentId: existing.agentId,
        visitId: existing.id,
        delay: delay,
        onRetry: () => unawaited(retryCall(existing.agentId, existing.id)),
      );
    }
    return failed;
  }
}
