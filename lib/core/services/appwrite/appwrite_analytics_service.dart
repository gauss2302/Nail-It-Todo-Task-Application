import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/core/logging/app_logger.dart';
import 'package:nail_it/core/services/analytics_service.dart';
import 'package:nail_it/features/analytics/domain/repositories/analytics_repository.dart';

class AppwriteAnalyticsService implements AnalyticsService {
  AppwriteAnalyticsService({
    required AnalyticsRepository analyticsRepository,
    required AppLogger logger,
  })  : _repo = analyticsRepository,
        _logger = logger;

  final AnalyticsRepository _repo;
  final AppLogger _logger;

  @override
  Future<Either<Failure, void>> trackAppOpen({required String userId}) {
    _logger.info('analytics: app_open');
    return _repo.logEvent(name: 'app_open', userId: userId);
  }

  @override
  Future<Either<Failure, void>> trackScreen({
    required String userId,
    required String screenName,
  }) {
    _logger.debug('analytics: screen_view $screenName');
    return _repo.logEvent(
      name: 'screen_view',
      userId: userId,
      screenName: screenName,
    );
  }

  @override
  Future<Either<Failure, void>> trackAction({
    required String userId,
    required String name,
    Map<String, dynamic>? properties,
  }) {
    return _repo.logEvent(
      name: name,
      userId: userId,
      properties: properties,
    );
  }

  @override
  Future<Either<Failure, void>> trackError({
    required String userId,
    required String message,
    String? context,
  }) {
    return _repo.logEvent(
      name: 'error',
      userId: userId,
      properties: {
        'message': message,
        if (context != null) 'context': context,
      },
    );
  }
}
