import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:id8devhub_assessment/data/datasources/firestore_photo_store.dart';

void main() {
  group('FirestorePhotoStore', () {
    test('builds and detects firestore URI references', () {
      final ref = FirestorePhotoStore.refFor(
        agentId: 'agent_1',
        visitId: 'visit-123',
        index: 0,
      );
      expect(ref, 'firestore:agents/agent_1/visits/visit-123/photos/photo_0');
      expect(FirestorePhotoStore.isFirestoreRef(ref), isTrue);
      expect(
        FirestorePhotoStore.isFirestoreRef('https://example.com/a.jpg'),
        isFalse,
      );
    });

    test('accepts photos under 900 KB and rejects oversized blobs', () {
      final okBytes = Uint8List(200 * 1024);
      expect(() => FirestorePhotoStore.validateSize(okBytes), returnsNormally);

      final tooBig = Uint8List(950 * 1024);
      expect(
        () => FirestorePhotoStore.validateSize(tooBig),
        throwsA(isA<StateError>()),
      );
    });
  });
}
