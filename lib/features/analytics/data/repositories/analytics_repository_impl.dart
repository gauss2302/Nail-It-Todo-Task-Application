import 'package:appwrite/id.dart';
import 'package:appwrite/permission.dart';
import 'package:appwrite/role.dart';
import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/config/app_config.dart';
import 'package:nail_it/core/error/exception.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/core/logging/app_logger.dart';
import 'package:nail_it/core/services/database_service.dart';
import 'package:nail_it/features/analytics/domain/repositories/analytics_repository.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  AnalyticsRepositoryImpl({
    required DatabaseService databaseService,
    required AppLogger logger,
  })  : _db = databaseService,
        _logger = logger;

  final DatabaseService _db;
  final AppLogger _logger;

  @override
  Future<Either<Failure, void>> logEvent({
    required String name,
    required String userId,
    Map<String, dynamic>? properties,
    String? screenName,
  }) async {
    try {
      await _db.createDocument(
        collectionId: AppConfig.collectionAnalyticsEvents,
        documentId: ID.unique(),
        data: {
          'userId': userId,
          'name': name,
          if (screenName != null) 'screen': screenName,
          if (properties != null) 'properties': properties,
          'createdAt': DateTime.now().toUtc().toIso8601String(),
        },
        permissions: [
          Permission.read(Role.user(userId)),
          Permission.update(Role.user(userId)),
        ],
      );
      return const Right(null);
    } on ServerException catch (e) {
      _logger.warning('Analytics write failed', e);
      return Left(ServerFailure(e.message));
    } catch (e, st) {
      _logger.warning('Analytics write failed', e);
      return Left(ServerFailure(e.toString()));
    }
  }
}
