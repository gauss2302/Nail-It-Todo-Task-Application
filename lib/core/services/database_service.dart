import 'package:appwrite/models.dart' as models;

/// Appwrite Databases abstraction for repositories and analytics.
abstract class DatabaseService {
  Future<models.Document> createDocument({
    required String collectionId,
    required String documentId,
    required Map<String, dynamic> data,
    List<dynamic>? permissions,
  });

  Future<models.Document> updateDocument({
    required String collectionId,
    required String documentId,
    required Map<String, dynamic> data,
    List<dynamic>? permissions,
  });

  Future<models.Document?> getDocument({
    required String collectionId,
    required String documentId,
  });

  Future<models.DocumentList> listDocuments({
    required String collectionId,
    List<String>? queries,
  });
}
