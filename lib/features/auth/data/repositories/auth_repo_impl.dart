import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/exception.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/core/network/network_info.dart';
import 'package:nail_it/core/storage/secure_storage.dart';
import 'package:nail_it/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:nail_it/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:nail_it/features/auth/data/models/auth_response_model.dart';
import 'package:nail_it/features/auth/data/models/user_model.dart';
import 'package:nail_it/features/auth/domain/entities/auth_oauth_provider.dart';
import 'package:nail_it/features/auth/domain/entities/auth_response.dart';
import 'package:nail_it/features/auth/domain/entities/user.dart';
import 'package:nail_it/features/auth/domain/repositories/auth_repo.dart';
import 'package:nail_it/features/user/domain/entities/user_profile_data.dart';
import 'package:nail_it/features/user/domain/repositories/user_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
    required this.secureStorage,
    required this.userRepository,
  });

  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;
  final SecureStorage secureStorage;
  final UserRepository userRepository;

  Future<User> _mergeProfile(User user) async {
    final profileResult = await userRepository.getUserProfileData(user.id);
    return profileResult.fold(
      (_) => user,
      (UserProfileData? data) {
        if (data == null) return user;
        final base = _toUserModel(user);
        return base.copyWith(
          avatarFileId: data.avatarFileId ?? base.avatarFileId,
          name: (data.displayName != null && data.displayName!.isNotEmpty)
              ? data.displayName!
              : base.name,
        );
      },
    );
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final token = await secureStorage.getAccessToken();
      if (token == null || token.isEmpty) {
        return const Left(AuthFailure('Not authenticated'));
      }

      if (await networkInfo.isConnected) {
        try {
          final user = await remoteDataSource.getCurrentUser();
          final merged = await _mergeProfile(user);
          final userModel = _toUserModel(merged);
          await localDataSource.cacheUser(userModel);
          return Right(merged);
        } on UnauthorizedException {
          await secureStorage.clearAuthData();
          await localDataSource.clearCachedUser();
          return const Left(UnauthorizedFailure('Session expired'));
        } catch (_) {
          try {
            final cachedUser = await localDataSource.getCachedUser();
            return Right(cachedUser);
          } on CacheException catch (e) {
            return Left(CacheFailure(e.message));
          }
        }
      } else {
        try {
          final cachedUser = await localDataSource.getCachedUser();
          return Right(cachedUser);
        } on CacheException catch (e) {
          return Left(CacheFailure(e.message));
        }
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthResponse>> login({
    required String email,
    required String password,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection available'));
    }
    try {
      final authResponse = await remoteDataSource.login(
        email: email,
        password: password,
      );
      final persisted = await _persistSession(authResponse);
      return Right(persisted);
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.logout();
        } catch (_) {}
      }
      await localDataSource.clearCachedUser();
      await secureStorage.clearAuthData();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthResponse>> refreshToken() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection available'));
    }
    try {
      final authResponse = await remoteDataSource.refreshToken();
      final persisted = await _persistSession(authResponse);
      return Right(persisted);
    } on UnauthorizedException catch (e) {
      await localDataSource.clearCachedUser();
      await secureStorage.clearAuthData();
      return Left(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthResponse>> loginWithOAuth(
    AuthOAuthProvider provider,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection available'));
    }
    try {
      final authResponse = await remoteDataSource.loginWithOAuth(provider);
      final persisted = await _persistSession(authResponse);
      return Right(persisted);
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthResponse>> register({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection available'));
    }
    try {
      final authResponse = await remoteDataSource.register(
        email: email,
        password: password,
        name: name,
      );
      final persisted = await _persistSession(authResponse);
      return Right(persisted);
    } on ConflictException catch (e) {
      return Left(ConflictFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<AuthResponse> _persistSession(AuthResponse authResponse) async {
    await secureStorage.setAccessToken(authResponse.accessToken);
    final merged = await _mergeProfile(authResponse.user);
    final userModel = _toUserModel(merged);
    await localDataSource.cacheUser(userModel);
    await secureStorage.setUserId(userModel.id);
    await secureStorage.setUserEmail(userModel.email);
    await secureStorage.setUserName(userModel.name);
    return AuthResponseModel(
      user: userModel,
      accessToken: authResponse.accessToken,
      expiresIn: authResponse.expiresIn,
      refreshToken: authResponse.refreshToken,
    );
  }

  UserModel _toUserModel(User user) {
    if (user is UserModel) return user;
    return UserModel(
      id: user.id,
      username: user.username,
      email: user.email,
      name: user.name,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
      avatarFileId: user.avatarFileId,
    );
  }
}
