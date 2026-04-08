import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';

abstract class SubscriptionRepository {
  Future<Either<Failure, void>> recordSubscriptionSnapshot({
    required String userId,
    required String status,
    String? productId,
    String? expiresAtIso,
  });
}
