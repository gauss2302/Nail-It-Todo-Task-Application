import 'dart:typed_data';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart' as enums;
import 'package:appwrite/models.dart' as models;
import 'package:nail_it/core/error/appwrite_exception_mapper.dart';
import 'package:nail_it/core/services/storage_service.dart';

class AppwriteStorageService implements StorageService {
  AppwriteStorageService({required Storage storage}) : _storage = storage;

  final Storage _storage;

  @override
  Future<models.File> createFile({
    required String bucketId,
    required String fileId,
    required dynamic file,
    List<dynamic>? permissions,
  }) async {
    try {
      return await _storage.createFile(
        bucketId: bucketId,
        fileId: fileId,
        file: file,
        permissions: permissions,
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<void> deleteFile({
    required String bucketId,
    required String fileId,
  }) async {
    try {
      await _storage.deleteFile(
        bucketId: bucketId,
        fileId: fileId,
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<Uint8List> getFileDownload({
    required String bucketId,
    required String fileId,
    String? token,
  }) async {
    try {
      return await _storage.getFileDownload(
        bucketId: bucketId,
        fileId: fileId,
        token: token,
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<Uint8List> getFilePreview({
    required String bucketId,
    required String fileId,
    int width = 256,
    int height = 256,
    String? token,
  }) async {
    try {
      return await _storage.getFilePreview(
        bucketId: bucketId,
        fileId: fileId,
        width: width,
        height: height,
        gravity: enums.ImageGravity.center,
        quality: 80,
        output: enums.ImageFormat.jpg,
        token: token,
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }
}
