import 'package:image_picker/image_picker.dart';

import '../../data/datasources/local_photo_datasource.dart';
import '../../domain/entities/visit.dart';
import '../../domain/entities/visit_enums.dart';

/// Encapsulates camera capture, multi-gallery selection, and draft building.
class LogVisitPhotoHelper {
  LogVisitPhotoHelper(this._photoDataSource);

  final LocalPhotoDataSource _photoDataSource;
  final ImagePicker _picker = ImagePicker();

  Future<String?> captureAndPersist({
    required String agentId,
    required String visitId,
  }) async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (picked == null) return null;
    return _photoDataSource.persistPhoto(
      sourcePath: picked.path,
      agentId: agentId,
      visitId: visitId,
    );
  }

  Future<List<String>> pickMultipleAndPersist({
    required String agentId,
    required String visitId,
  }) async {
    final files = await _picker.pickMultiImage(
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    final paths = <String>[];
    for (final file in files) {
      paths.add(
        await _photoDataSource.persistPhoto(
          sourcePath: file.path,
          agentId: agentId,
          visitId: visitId,
        ),
      );
    }
    return paths;
  }

  /// Constructs a [Visit] entity ready for optimistic offline persistence.
  Visit buildDraft({
    required String id,
    required String agentId,
    required String shopName,
    required VisitOutcome outcome,
    required String note,
    required DateTime visitDate,
    required List<String> localPhotoPaths,
    required List<String> remotePhotoUrls,
    DateTime? createdAt,
  }) {
    final now = DateTime.now();
    final pending = remotePhotoUrls.length < localPhotoPaths.length;
    return Visit(
      id: id,
      agentId: agentId,
      shopName: shopName.trim(),
      outcome: outcome,
      note: note.trim(),
      visitDate: visitDate,
      createdAt: createdAt ?? now,
      updatedAt: now,
      localPhotoPaths: localPhotoPaths.toList(),
      remotePhotoUrls: remotePhotoUrls.toList(),
      photoSyncStatus: localPhotoPaths.isEmpty
          ? PhotoSyncStatus.none
          : (pending ? PhotoSyncStatus.pending : PhotoSyncStatus.synced),
    );
  }
}
