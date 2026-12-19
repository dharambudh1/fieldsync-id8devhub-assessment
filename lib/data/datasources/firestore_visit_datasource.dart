import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../core/constants/app_constants.dart';
import '../models/visit_model.dart';
import 'firestore_photo_store.dart';

/// Result returned from a remote Firestore + Storage sync attempt.
class RemoteSyncResult {
  const RemoteSyncResult({
    this.remotePhotoUrls = const [],
    this.usedLocalStub = false,
  });

  final List<String> remotePhotoUrls;
  final bool usedLocalStub;
}

abstract class RemoteVisitDataSource {
  bool get isConfigured;

  /// Uploads optional shop photos and upserts the visit document remotely.
  /// Calls [onPhotoUploaded] after each file succeeds so partial progress is
  /// checkpointed locally instead of re-uploading completed photos.
  Future<RemoteSyncResult> upsertVisit(
    VisitModel visit, {
    void Function(List<String> uploadedUrls)? onPhotoUploaded,
  });

  Future<List<VisitModel>> fetchVisits(String agentId);

  /// Watches real-time Firestore `hasPendingWrites` flags.
  Stream<Map<String, bool>> watchPendingWriteFlags(String agentId);
}

/// Real Cloud Firestore + Firebase Storage datasource with offline disk
/// persistence enabled (`CACHE_SIZE_UNLIMITED`).
class FirestoreVisitDataSource implements RemoteVisitDataSource {
  FirestoreVisitDataSource({
    this._firestore,
    this._storage,
    FirestorePhotoStore? photoStore,
  }) : _photoStore = photoStore ?? const FirestorePhotoStore();

  final FirebaseFirestore? _firestore;
  final FirebaseStorage? _storage;
  final FirestorePhotoStore _photoStore;

  @override
  bool get isConfigured => _firestore != null;

  CollectionReference<Map<String, dynamic>> _visitsRef(String agentId) =>
      _firestore!
          .collection(AppConstants.agentsCollection)
          .doc(agentId)
          .collection(AppConstants.visitsCollection);

  /// Explicitly enables Firestore disk persistence on mobile platforms.
  static void configureOfflinePersistence(FirebaseFirestore firestore) {
    firestore.settings = const Settings(
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  @override
  Future<RemoteSyncResult> upsertVisit(
    VisitModel visit, {
    void Function(List<String> uploadedUrls)? onPhotoUploaded,
  }) async {
    if (!isConfigured) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return RemoteSyncResult(
        remotePhotoUrls: visit.remotePhotoUrls,
        usedLocalStub: true,
      );
    }

    final uploadedUrls = <String>[...visit.remotePhotoUrls];
    if (!visit.isDeleted) {
      for (var i = uploadedUrls.length; i < visit.localPhotoPaths.length; i++) {
        final file = File(visit.localPhotoPaths[i]);
        if (!await file.exists()) continue;
        final savedRef = await _persistPhoto(visit, i, file);
        uploadedUrls.add(savedRef);
        onPhotoUploaded?.call(List<String>.unmodifiable(uploadedUrls));
      }
    }

    final payload = visit.toFirestoreMap()
      ..['remotePhotoUrls'] = uploadedUrls
      ..['serverUpdatedAt'] = FieldValue.serverTimestamp();

    await _visitsRef(visit.agentId)
        .doc(visit.id)
        .set(payload, SetOptions(merge: true))
        .timeout(const Duration(seconds: 8));

    return RemoteSyncResult(remotePhotoUrls: uploadedUrls);
  }

  /// Stores each photo directly in Firestore (`photos` subcollection Blob)
  /// so persistence works on the free Spark plan without Storage/Blaze.
  /// Falls back to Firebase Storage only when explicitly preferred later.
  Future<String> _persistPhoto(VisitModel visit, int index, File file) async {
    try {
      return await _photoStore.uploadPhoto(
        firestore: _firestore!,
        agentId: visit.agentId,
        visitId: visit.id,
        index: index,
        file: file,
      );
    } catch (_) {
      if (_storage == null) rethrow;
      final ref = _storage.ref(
        '${AppConstants.storagePhotosPrefix}/${visit.agentId}/${visit.id}_$index.jpg',
      );
      final task = await ref.putFile(file).timeout(const Duration(seconds: 15));
      return task.ref.getDownloadURL();
    }
  }

  @override
  Future<List<VisitModel>> fetchVisits(String agentId) async {
    if (!isConfigured) return [];
    final snapshot = await _visitsRef(agentId)
        .get()
        .timeout(const Duration(seconds: 8));
    return snapshot.docs.map((doc) => VisitModel.fromMap(doc.data())).toList();
  }

  @override
  Stream<Map<String, bool>> watchPendingWriteFlags(String agentId) {
    if (!isConfigured) return const Stream.empty();
    return _visitsRef(agentId)
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => {
            for (final doc in snapshot.docs)
              doc.id: doc.metadata.hasPendingWrites,
          },
        );
  }
}
