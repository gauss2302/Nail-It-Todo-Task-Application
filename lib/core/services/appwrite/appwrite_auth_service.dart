import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart' as enums;
import 'package:appwrite/id.dart';
import 'package:nail_it/core/config/app_config.dart';
import 'package:nail_it/core/error/appwrite_exception_mapper.dart';
import 'package:nail_it/core/services/auth_service.dart';
import 'package:nail_it/features/auth/data/models/auth_response_model.dart';
import 'package:nail_it/features/auth/data/models/user_model.dart';

class AppwriteAuthService implements AuthService {
  AppwriteAuthService({required Account account}) : _account = account;

  final Account _account;

  @override
  Future<AuthResponseModel> createEmailPasswordSession({
    required String email,
    required String password,
  }) async {
    try {
      await _account.createEmailPasswordSession(
        email: email,
        password: password,
      );
      return await refreshJwt();
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<AuthResponseModel> registerWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      await _account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: name,
      );
      return await createEmailPasswordSession(
        email: email,
        password: password,
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<UserModel> getCurrentAccount() async {
    try {
      final user = await _account.get();
      return _mapUser(user);
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<AuthResponseModel> refreshJwt() async {
    try {
      final jwt = await _account.createJWT(duration: AppConfig.jwtDuration);
      final user = await _account.get();
      return AuthResponseModel(
        user: _mapUser(user),
        accessToken: jwt.jwt,
        expiresIn: AppConfig.jwtDuration,
        refreshToken: '',
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<void> deleteCurrentSession() async {
    try {
      await _account.deleteSession(sessionId: 'current');
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  @override
  Future<void> createOAuth2Session({
    required enums.OAuthProvider provider,
    String? successUrl,
    String? failureUrl,
    List<String>? scopes,
  }) async {
    try {
      await _account.createOAuth2Session(
        provider: provider,
        success: successUrl,
        failure: failureUrl,
        scopes: scopes,
      );
    } catch (e, st) {
      throw mapAppwriteException(e, st);
    }
  }

  UserModel _mapUser(User user) {
    final id = user.$id;
    final email = user.email;
    final name = user.name;
    final created = user.$createdAt;
    final updated = user.$updatedAt;
    return UserModel(
      id: id,
      username: email,
      email: email,
      name: name,
      createdAt: DateTime.tryParse(created) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(updated) ?? DateTime.now(),
      avatarFileId: null,
    );
  }
}
