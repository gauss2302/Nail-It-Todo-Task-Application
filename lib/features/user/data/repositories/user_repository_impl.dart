import 'package:appwrite/permission.dart';
import 'package:appwrite/role.dart';
import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/config/app_config.dart';
import 'package:nail_it/core/error/exception.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/core/services/database_service.dart';
import 'package:nail_it/features/user/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl({required DatabaseService databaseService})
      : _db = databaseService;

  final DatabaseService _db;

  @override
  Future<Either<Failure, void>> upsertCurrentUserProfile({
    required String userId,
    required String email,
    required String name,
    String? phone,
  }) async {
    try {
      final collectionId = AppConfig.collectionUsers;
      final existing = await _db.getDocument(
        collectionId: collectionId,
        documentId: userId,
      );

      final data = <String, dynamic>{
        'userId': userId,
        'email': email,
        'name': name,
        if (phone != null) 'phone': phone,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };

      final perms = [
        Permission.read(Role.user(userId)),
        Permission.update(Role.user(userId)),
      ];

      if (existing == null) {
        data['createdAt'] = DateTime.now().toUtc().toIso8601String();
        await _db.createDocument(
          collectionId: collectionId,
          documentId: userId,
          data: data,
          permissions: perms,
        );
      } else {
        await _db.updateDocument(
          collectionId: collectionId,
          documentId: userId,
          data: data,
          permissions: perms,
        );
      }

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
