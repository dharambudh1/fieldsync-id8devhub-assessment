import 'visit_enums.dart';

/// Core domain entity representing a single field agent shop visit.
class Visit {
  const Visit({
    required this.id,
    required this.agentId,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.visitDate,
    required this.createdAt,
    required this.updatedAt,
    this.localPhotoPaths = const [],
    this.remotePhotoUrls = const [],
    this.photoSyncStatus = PhotoSyncStatus.none,
    this.syncStatus = SyncStatus.pending,
    this.retryCount = 0,
    this.lastError,
    this.nextRetryAt,
    this.isDeleted = false,
  });

  final String id;
  final String agentId;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime visitDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Paths to shop-front photos copied into persistent app storage.
  final List<String> localPhotoPaths;

  /// Remote URLs returned after uploading to Firebase Storage.
  final List<String> remotePhotoUrls;
  final PhotoSyncStatus photoSyncStatus;

  final SyncStatus syncStatus;
  final int retryCount;
  final String? lastError;
  final DateTime? nextRetryAt;

  /// Soft-delete tombstone so offline deletions sync reliably to Firestore.
  final bool isDeleted;

  int get photoCount => localPhotoPaths.length > remotePhotoUrls.length
      ? localPhotoPaths.length
      : remotePhotoUrls.length;

  bool get hasPhoto => photoCount > 0;

  bool get needsSync =>
      syncStatus == SyncStatus.pending ||
      syncStatus == SyncStatus.failed ||
      (hasPhoto &&
          (photoSyncStatus == PhotoSyncStatus.pending ||
              photoSyncStatus == PhotoSyncStatus.failed));

  String get shortId => id.length > 8 ? id.substring(0, 8).toUpperCase() : id;

  Visit copyWith({
    String? id,
    String? agentId,
    String? shopName,
    VisitOutcome? outcome,
    String? note,
    DateTime? visitDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? localPhotoPaths,
    List<String>? remotePhotoUrls,
    PhotoSyncStatus? photoSyncStatus,
    SyncStatus? syncStatus,
    int? retryCount,
    String? lastError,
    bool clearLastError = false,
    DateTime? nextRetryAt,
    bool clearNextRetryAt = false,
    bool? isDeleted,
  }) => Visit(
    id: id ?? this.id,
    agentId: agentId ?? this.agentId,
    shopName: shopName ?? this.shopName,
    outcome: outcome ?? this.outcome,
    note: note ?? this.note,
    visitDate: visitDate ?? this.visitDate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    localPhotoPaths: localPhotoPaths ?? this.localPhotoPaths,
    remotePhotoUrls: remotePhotoUrls ?? this.remotePhotoUrls,
    photoSyncStatus: photoSyncStatus ?? this.photoSyncStatus,
    syncStatus: syncStatus ?? this.syncStatus,
    retryCount: retryCount ?? this.retryCount,
    lastError: clearLastError ? null : (lastError ?? this.lastError),
    nextRetryAt: clearNextRetryAt ? null : (nextRetryAt ?? this.nextRetryAt),
    isDeleted: isDeleted ?? this.isDeleted,
  );
}
