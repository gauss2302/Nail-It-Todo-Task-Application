import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';

/// High-level analytics: app open, screen views, actions, errors.
abstract class AnalyticsService {
  Future<Either<Failure, void>> trackAppOpen({required String userId});

  Future<Either<Failure, void>> trackScreen({
    required String userId,
    required String screenName,
  });

  Future<Either<Failure, void>> trackAction({
    required String userId,
    required String name,
    Map<String, dynamic>? properties,
  });

  Future<Either<Failure, void>> trackError({
    required String userId,
    required String message,
    String? context,
  });
}
