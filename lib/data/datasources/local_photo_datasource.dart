import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Copies captured/picked photos into persistent app documents storage so
/// file paths survive OS temp-cache cleanups, restarts, and agent switches.
class LocalPhotoDataSource {
  static int _sequence = 0;

  Future<String> persistPhoto({
    required String sourcePath,
    required String agentId,
    required String visitId,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final photosDir = Directory('${docsDir.path}/visit_photos/$agentId');
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }

    final ext = _extensionOf(sourcePath);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final targetPath =
        '${photosDir.path}/${visitId}_${stamp}_${_sequence++}$ext';
    final sourceFile = File(sourcePath);
    final copied = await sourceFile.copy(targetPath);
    return copied.path;
  }

  bool exists(String? path) {
    if (path == null || path.isEmpty) return false;
    return File(path).existsSync();
  }

  String _extensionOf(String path) {
    final dot = path.lastIndexOf('.');
    if (dot == -1 || dot < path.lastIndexOf('/')) return '.jpg';
    final ext = path.substring(dot);
    return ext.length <= 5 ? ext : '.jpg';
  }
}
