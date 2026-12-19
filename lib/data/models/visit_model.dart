import '../../domain/entities/visit.dart';
import '../../domain/entities/visit_enums.dart';

/// Serialization model mapping [Visit] to/from local JSON and Firestore maps.
class VisitModel extends Visit {
  const VisitModel({
    required super.id,
    required super.agentId,
    required super.shopName,
    required super.outcome,
    required super.note,
    required super.visitDate,
    required super.createdAt,
    required super.updatedAt,
    super.localPhotoPaths,
    super.remotePhotoUrls,
    super.photoSyncStatus,
    super.syncStatus,
    super.retryCount,
    super.lastError,
    super.nextRetryAt,
    super.isDeleted,
  });

  factory VisitModel.fromEntity(Visit visit) => VisitModel(
    id: visit.id,
    agentId: visit.agentId,
    shopName: visit.shopName,
    outcome: visit.outcome,
    note: visit.note,
    visitDate: visit.visitDate,
    createdAt: visit.createdAt,
    updatedAt: visit.updatedAt,
    localPhotoPaths: List<String>.unmodifiable(visit.localPhotoPaths),
    remotePhotoUrls: List<String>.unmodifiable(visit.remotePhotoUrls),
    photoSyncStatus: visit.photoSyncStatus,
    syncStatus: visit.syncStatus,
    retryCount: visit.retryCount,
    lastError: visit.lastError,
    nextRetryAt: visit.nextRetryAt,
    isDeleted: visit.isDeleted,
  );

  factory VisitModel.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value, DateTime fallback) {
      if (value is DateTime) return value;
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value) ?? fallback;
      }
      if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
      return fallback;
    }

    List<String> parseList(dynamic listVal, dynamic legacySingle) {
      if (listVal is List) {
        return listVal.whereType<String>().where((s) => s.isNotEmpty).toList();
      }
      if (legacySingle is String && legacySingle.isNotEmpty) {
        return [legacySingle];
      }
      return const [];
    }

    final now = DateTime.now();
    return VisitModel(
      id: map['id'] as String? ?? '',
      agentId: map['agentId'] as String? ?? '',
      shopName: map['shopName'] as String? ?? '',
      outcome: VisitOutcome.fromName(map['outcome'] as String?),
      note: map['note'] as String? ?? '',
      visitDate: parseDate(map['visitDate'], now),
      createdAt: parseDate(map['createdAt'], now),
      updatedAt: parseDate(map['updatedAt'], now),
      localPhotoPaths: parseList(map['localPhotoPaths'], map['localPhotoPath']),
      remotePhotoUrls: parseList(map['remotePhotoUrls'], map['remotePhotoUrl']),
      photoSyncStatus: PhotoSyncStatus.fromName(
        map['photoSyncStatus'] as String?,
      ),
      syncStatus: SyncStatus.fromName(map['syncStatus'] as String?),
      retryCount: (map['retryCount'] as num?)?.toInt() ?? 0,
      lastError: map['lastError'] as String?,
      nextRetryAt: map['nextRetryAt'] != null
          ? parseDate(map['nextRetryAt'], now)
          : null,
      isDeleted: map['isDeleted'] as bool? ?? false,
    );
  }

  VisitModel copyWithUrls(List<String> urls) =>
      VisitModel.fromEntity(copyWith(remotePhotoUrls: urls));

  Map<String, dynamic> toLocalMap() => {
    'id': id,
    'agentId': agentId,
    'shopName': shopName,
    'outcome': outcome.name,
    'note': note,
    'visitDate': visitDate.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'localPhotoPaths': localPhotoPaths,
    'remotePhotoUrls': remotePhotoUrls,
    'photoSyncStatus': photoSyncStatus.name,
    'syncStatus': syncStatus.name,
    'retryCount': retryCount,
    'lastError': lastError,
    'nextRetryAt': nextRetryAt?.toIso8601String(),
    'isDeleted': isDeleted,
  };

  /// Payload sent to Cloud Firestore (omits device-only transient fields).
  Map<String, dynamic> toFirestoreMap() => {
    'id': id,
    'agentId': agentId,
    'shopName': shopName,
    'outcome': outcome.name,
    'note': note,
    'visitDate': visitDate.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'remotePhotoUrls': remotePhotoUrls,
    'photoSyncStatus': photoSyncStatus.name,
    'isDeleted': isDeleted,
  };
}
