import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/features/user/domain/entities/user_profile_data.dart';

/// User profile documents in Appwrite (collection `users`).
abstract class UserRepository {
  /// Reads profile document for merge into [User] (avatar, display name).
  Future<Either<Failure, UserProfileData?>> getUserProfileData(String userId);

  Future<Either<Failure, void>> upsertCurrentUserProfile({
    required String userId,
    required String email,
    required String name,
    String? phone,
    String? avatarFileId,
  });
}
