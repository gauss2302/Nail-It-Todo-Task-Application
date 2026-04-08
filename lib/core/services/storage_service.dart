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
}
