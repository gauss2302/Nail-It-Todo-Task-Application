import 'package:appwrite/enums.dart' as enums;
import 'package:nail_it/core/error/exception.dart';
import 'package:nail_it/core/services/auth_service.dart';
import 'package:nail_it/features/auth/domain/entities/auth_oauth_provider.dart';
import 'package:nail_it/features/auth/data/models/auth_response_model.dart';
import 'package:nail_it/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  });

  Future<AuthResponseModel> register({
    required String email,
    required String password,
    required String name,
  });

  Future<void> logout();

  Future<AuthResponseModel> refreshToken();

  Future<UserModel> getCurrentUser();

  Future<AuthResponseModel> loginWithOAuth(AuthOAuthProvider provider);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required AuthService authService})
      : _authService = authService;

  final AuthService _authService;

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      return await _authService.getCurrentAccount();
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      return await _authService.createEmailPasswordSession(
        email: email,
        password: password,
      );
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _authService.deleteCurrentSession();
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AuthResponseModel> refreshToken() async {
    try {
      return await _authService.refreshJwt();
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AuthResponseModel> loginWithOAuth(AuthOAuthProvider provider) async {
    try {
      final oauth = switch (provider) {
        AuthOAuthProvider.google => enums.OAuthProvider.google,
        AuthOAuthProvider.apple => enums.OAuthProvider.apple,
      };
      await _authService.createOAuth2Session(provider: oauth);
      return await _authService.refreshJwt();
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AuthResponseModel> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      return await _authService.registerWithEmailPassword(
        email: email,
        password: password,
        name: name,
      );
    } catch (e) {
      if (e is ConflictException) rethrow;
      throw ServerException(message: e.toString());
    }
  }
}
