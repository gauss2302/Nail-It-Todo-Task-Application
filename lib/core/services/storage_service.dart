import 'dart:typed_data';

import 'package:appwrite/models.dart' as models;

abstract class StorageService {
  Future<models.File> createFile({
    required String bucketId,
    required String fileId,
    required dynamic file,
    List<dynamic>? permissions,
  });

  Future<void> deleteFile({
    required String bucketId,
    required String fileId,
  });

  Future<Uint8List> getFileDownload({
    required String bucketId,
    required String fileId,
    String? token,
  });

  /// Resized image bytes for display (uses Appwrite image API).
  Future<Uint8List> getFilePreview({
    required String bucketId,
    required String fileId,
    int width,
    int height,
    String? token,
  });
}
