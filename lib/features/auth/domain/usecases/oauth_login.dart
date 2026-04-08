import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/core/usecase/usecase.dart';
import 'package:nail_it/features/auth/domain/entities/auth_oauth_provider.dart';
import 'package:nail_it/features/auth/domain/entities/auth_response.dart';
import 'package:nail_it/features/auth/domain/repositories/auth_repo.dart';

class OAuthLogin implements UseCase<AuthResponse, AuthOAuthProvider> {
  OAuthLogin(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthResponse>> call(AuthOAuthProvider params) {
    return _repository.loginWithOAuth(params);
  }
}
