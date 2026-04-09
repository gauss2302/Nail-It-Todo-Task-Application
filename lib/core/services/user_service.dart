import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/features/user/domain/repositories/user_repository.dart';

/// Application-level user profile orchestration (uses domain repository).
abstract class UserService {
  Future<Either<Failure, void>> syncProfile({
    required String userId,
    required String email,
    required String name,
    String? phone,
    String? avatarFileId,
  });
}

class UserServiceImpl implements UserService {
  UserServiceImpl({required UserRepository userRepository})
      : _repo = userRepository;

  final UserRepository _repo;

  @override
  Future<Either<Failure, void>> syncProfile({
    required String userId,
    required String email,
    required String name,
    String? phone,
    String? avatarFileId,
  }) {
    return _repo.upsertCurrentUserProfile(
      userId: userId,
      email: email,
      name: name,
      phone: phone,
      avatarFileId: avatarFileId,
    );
  }
}
