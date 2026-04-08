import 'package:appwrite/id.dart';
import 'package:appwrite/permission.dart';
import 'package:appwrite/role.dart';
import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/config/app_config.dart';
import 'package:nail_it/core/error/exception.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/core/services/database_service.dart';
import 'package:nail_it/features/subscription/domain/repositories/subscription_repository.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  SubscriptionRepositoryImpl({required DatabaseService databaseService})
      : _db = databaseService;

  final DatabaseService _db;

  @override
  Future<Either<Failure, void>> recordSubscriptionSnapshot({
    required String userId,
    required String status,
    String? productId,
    String? expiresAtIso,
  }) async {
    try {
      final docId = ID.unique();
      await _db.createDocument(
        collectionId: AppConfig.collectionSubscriptions,
        documentId: docId,
        data: {
          'userId': userId,
          'status': status,
          if (productId != null) 'productId': productId,
          if (expiresAtIso != null) 'expiresAt': expiresAtIso,
          'createdAt': DateTime.now().toUtc().toIso8601String(),
        },
        permissions: [
          Permission.read(Role.user(userId)),
          Permission.update(Role.user(userId)),
        ],
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
