import '../../core/constants/visit_strings.dart';

/// Business outcome recorded by a field agent during a shop visit.
enum VisitOutcome {
  orderPlaced(VisitStrings.outcomeOrderPlaced),
  followUp(VisitStrings.outcomeFollowUp),
  shopClosed(VisitStrings.outcomeShopClosed),
  noOrder(VisitStrings.outcomeNoOrder),
  demoDone(VisitStrings.outcomeDemoDone);

  const VisitOutcome(this.label);

  final String label;

  /// Resolves an outcome from its enum name or display label.
  static VisitOutcome fromName(String? value) => VisitOutcome.values.firstWhere(
    (e) => e.name == value || e.label.toLowerCase() == value?.toLowerCase(),
    orElse: () => VisitOutcome.followUp,
  );
}

/// Remote synchronization state of a visit record.
enum SyncStatus {
  pending(VisitStrings.syncPending),
  syncing(VisitStrings.syncSyncing),
  synced(VisitStrings.syncSynced),
  failed(VisitStrings.syncFailed);

  const SyncStatus(this.label);

  final String label;

  static SyncStatus fromName(String? value) => SyncStatus.values.firstWhere(
    (e) => e.name == value,
    orElse: () => SyncStatus.pending,
  );
}

/// Upload state of the optional shop-front photo.
enum PhotoSyncStatus {
  none(VisitStrings.photoNone),
  pending(VisitStrings.photoPending),
  uploading(VisitStrings.photoUploading),
  synced(VisitStrings.photoSynced),
  failed(VisitStrings.photoFailed);

  const PhotoSyncStatus(this.label);

  final String label;

  static PhotoSyncStatus fromName(String? value) => PhotoSyncStatus.values
      .firstWhere((e) => e.name == value, orElse: () => PhotoSyncStatus.none);
}
