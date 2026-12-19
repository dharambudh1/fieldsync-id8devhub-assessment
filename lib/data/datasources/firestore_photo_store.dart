import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';

/// Persists shop-front photos directly inside a Firestore subcollection:
/// `agents/{agentId}/visits/{visitId}/photos/photo_{index}`
///
/// Uses Firestore's native [Blob] type (~33% smaller than base64) so photos
/// work on the free Spark plan without requiring Firebase Storage.
class FirestorePhotoStore {
  const FirestorePhotoStore();

  /// Subcollection name under each visit document.
  static const String photosCollection = 'photos';

  /// URI prefix stored in `remotePhotoUrls` for Firestore-backed photos.
  static const String uriPrefix = 'firestore:';

  /// Conservative cap below Firestore's 1 MiB per-document limit.
  static const int maxBytesPerPhoto = 900 * 1024;

  /// Returns `true` when [ref] points to a Firestore `photos` document.
  static bool isFirestoreRef(String ref) => ref.startsWith(uriPrefix);

  /// Builds a stable checkpoint URI for a photo document.
  static String refFor({
    required String agentId,
    required String visitId,
    required int index,
  }) =>
      '$uriPrefix${AppConstants.agentsCollection}/$agentId/'
      '${AppConstants.visitsCollection}/$visitId/$photosCollection/photo_$index';

  /// Validates [bytes] against Firestore's 1 MiB document size ceiling.
  static void validateSize(Uint8List bytes) {
    if (bytes.length > maxBytesPerPhoto) {
      throw StateError(
        'Photo exceeds Firestore 900 KB limit '
        '(${(bytes.length / 1024).round()} KB).',
      );
    }
  }

  /// Writes [file] bytes as a native [Blob] document in Firestore.
  Future<String> uploadPhoto({
    required FirebaseFirestore firestore,
    required String agentId,
    required String visitId,
    required int index,
    required File file,
  }) async {
    final bytes = await file.readAsBytes();
    validateSize(bytes);

    final docId = 'photo_$index';
    await firestore
        .collection(AppConstants.agentsCollection)
        .doc(agentId)
        .collection(AppConstants.visitsCollection)
        .doc(visitId)
        .collection(photosCollection)
        .doc(docId)
        .set({
          'index': index,
          'mimeType': _mimeTypeOf(file.path),
          'sizeBytes': bytes.length,
          'data': Blob(bytes),
          'updatedAt': FieldValue.serverTimestamp(),
        })
        .timeout(const Duration(seconds: 15));

    return refFor(agentId: agentId, visitId: visitId, index: index);
  }

  /// Reads raw photo bytes back from a `firestore:...` reference string.
  Future<Uint8List?> fetchPhotoBytes({
    required FirebaseFirestore firestore,
    required String ref,
  }) async {
    if (!isFirestoreRef(ref)) return null;
    final path = ref.substring(uriPrefix.length);
    final snap = await firestore.doc(path).get();
    final blob = snap.data()?['data'];
    return blob is Blob ? blob.bytes : null;
  }

  static String _mimeTypeOf(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
