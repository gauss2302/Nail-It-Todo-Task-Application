import 'package:appwrite/enums.dart' as enums;
import 'package:nail_it/features/auth/data/models/auth_response_model.dart';
import 'package:nail_it/features/auth/data/models/user_model.dart';

/// Appwrite Account abstraction for the data layer (not domain).
abstract class AuthService {
  Future<AuthResponseModel> createEmailPasswordSession({
    required String email,
    required String password,
  });

  Future<AuthResponseModel> registerWithEmailPassword({
    required String email,
    required String password,
    required String name,
  });

  Future<UserModel> getCurrentAccount();

  Future<AuthResponseModel> refreshJwt();

  Future<void> deleteCurrentSession();

  /// Opens system browser / ASWebAuthenticationSession for OAuth.
  Future<void> createOAuth2Session({
    required enums.OAuthProvider provider,
    String? successUrl,
    String? failureUrl,
    List<String>? scopes,
  });
}
