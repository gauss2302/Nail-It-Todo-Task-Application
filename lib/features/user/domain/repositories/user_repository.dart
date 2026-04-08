import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';

/// User profile documents in Appwrite (collection `users`).
abstract class UserRepository {
  Future<Either<Failure, void>> upsertCurrentUserProfile({
    required String userId,
    required String email,
    required String name,
    String? phone,
  });
}
