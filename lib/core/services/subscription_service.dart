import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/features/subscription/domain/repositories/subscription_repository.dart';

/// Persists subscription state to Appwrite (RevenueCat or other billing can call this).
abstract class SubscriptionService {
  Future<Either<Failure, void>> recordSnapshot({
    required String userId,
    required String status,
    String? productId,
    DateTime? expiresAt,
  });
}

class SubscriptionServiceImpl implements SubscriptionService {
  SubscriptionServiceImpl({required SubscriptionRepository subscriptionRepository})
      : _repo = subscriptionRepository;

  final SubscriptionRepository _repo;

  @override
  Future<Either<Failure, void>> recordSnapshot({
    required String userId,
    required String status,
    String? productId,
    DateTime? expiresAt,
  }) {
    return _repo.recordSubscriptionSnapshot(
      userId: userId,
      status: status,
      productId: productId,
      expiresAtIso: expiresAt?.toUtc().toIso8601String(),
    );
  }
}
