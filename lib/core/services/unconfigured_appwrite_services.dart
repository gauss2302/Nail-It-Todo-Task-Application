import 'dart:typed_data';

import 'package:appwrite/enums.dart' as enums;
import 'package:appwrite/models.dart' as models;
import 'package:nail_it/core/services/auth_service.dart';
import 'package:nail_it/core/services/database_service.dart';
import 'package:nail_it/core/services/storage_service.dart';
import 'package:nail_it/features/auth/data/models/auth_response_model.dart';
import 'package:nail_it/features/auth/data/models/user_model.dart';

Never _cfgError() => throw StateError(
      'Appwrite is not configured. Copy env.example to .env and set APPWRITE_ENDPOINT and APPWRITE_PROJECT_ID.',
    );

class UnconfiguredAuthService implements AuthService {
  @override
  Future<AuthResponseModel> createEmailPasswordSession({
    required String email,
    required String password,
  }) =>
      throw _cfgError();

  @override
  Future<void> createOAuth2Session({
    required enums.OAuthProvider provider,
    String? successUrl,
    String? failureUrl,
    List<String>? scopes,
  }) =>
      throw _cfgError();

  @override
  Future<void> deleteCurrentSession() => throw _cfgError();

  @override
  Future<UserModel> getCurrentAccount() => throw _cfgError();

  @override
  Future<AuthResponseModel> refreshJwt() => throw _cfgError();

  @override
  Future<AuthResponseModel> registerWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) =>
      throw _cfgError();
}

class UnconfiguredDatabaseService implements DatabaseService {
  @override
  Future<models.Document> createDocument({
    required String collectionId,
    required String documentId,
    required Map<String, dynamic> data,
    List<dynamic>? permissions,
  }) =>
      throw _cfgError();

  @override
  Future<models.Document?> getDocument({
    required String collectionId,
    required String documentId,
  }) =>
      throw _cfgError();

  @override
  Future<models.DocumentList> listDocuments({
    required String collectionId,
    List<String>? queries,
  }) =>
      throw _cfgError();

  @override
  Future<models.Document> updateDocument({
    required String collectionId,
    required String documentId,
    required Map<String, dynamic> data,
    List<dynamic>? permissions,
  }) =>
      throw _cfgError();
}

class UnconfiguredStorageService implements StorageService {
  @override
  Future<models.File> createFile({
    required String bucketId,
    required String fileId,
    required dynamic file,
    List<dynamic>? permissions,
  }) =>
      throw _cfgError();

  @override
  Future<void> deleteFile({
    required String bucketId,
    required String fileId,
  }) =>
      throw _cfgError();

  @override
  Future<Uint8List> getFileDownload({
    required String bucketId,
    required String fileId,
    String? token,
  }) =>
      throw _cfgError();

  @override
  Future<Uint8List> getFilePreview({
    required String bucketId,
    required String fileId,
    int width = 256,
    int height = 256,
    String? token,
  }) =>
      throw _cfgError();
}
