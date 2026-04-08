import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:nail_it/core/config/app_config.dart';
import 'package:nail_it/core/error/appwrite_exception_mapper.dart';
import 'package:nail_it/core/error/exception.dart';
import 'package:nail_it/core/services/database_service.dart';

class AppwriteDatabaseService implements DatabaseService {
  AppwriteDatabaseService({required Databases databases}) : _db = databases;

  final Databases _db;

  String get _databaseId => AppConfig.appwriteDatabaseId;

  @override
  Future<models.Document> createDocument({
    required String collectionId,
    required String documentId,
    required Map<String, dynamic> data,
    List<dynamic>? permissions,
  }) async {
    try {
      return await _db.createDocument(
        databaseId: _databaseId,
        collectionId: collectionId,
        documentId: documentId,
        data: data,
        permissions: permissions,
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<models.Document> updateDocument({
    required String collectionId,
    required String documentId,
    required Map<String, dynamic> data,
    List<dynamic>? permissions,
  }) async {
    try {
      return await _db.updateDocument(
        databaseId: _databaseId,
        collectionId: collectionId,
        documentId: documentId,
        data: data,
        permissions: permissions,
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<models.Document?> getDocument({
    required String collectionId,
    required String documentId,
  }) async {
    try {
      return await _db.getDocument(
        databaseId: _databaseId,
        collectionId: collectionId,
        documentId: documentId,
      );
    } catch (e, st) {
      final mapped = mapAppwriteException(e, st);
      if (mapped is NotFoundException) return null;
      throw mapped;
    }
  }

  @override
  Future<models.DocumentList> listDocuments({
    required String collectionId,
    List<String>? queries,
  }) async {
    try {
      return await _db.listDocuments(
        databaseId: _databaseId,
        collectionId: collectionId,
        queries: queries,
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }
}
