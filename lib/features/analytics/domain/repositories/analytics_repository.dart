import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';

abstract class AnalyticsRepository {
  Future<Either<Failure, void>> logEvent({
    required String name,
    required String userId,
    Map<String, dynamic>? properties,
    String? screenName,
  });
}
