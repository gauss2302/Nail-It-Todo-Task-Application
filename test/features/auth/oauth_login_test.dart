import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/features/auth/data/models/user_model.dart';
import 'package:nail_it/features/auth/domain/entities/auth_oauth_provider.dart';
import 'package:nail_it/features/auth/domain/entities/auth_response.dart';
import 'package:nail_it/features/auth/domain/repositories/auth_repo.dart';
import 'package:nail_it/features/auth/domain/usecases/oauth_login.dart';

class _MockAuthRepo extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepo repo;
  late OAuthLogin useCase;

  setUp(() {
    repo = _MockAuthRepo();
    useCase = OAuthLogin(repo);
  });

  test('OAuthLogin returns AuthResponse on success', () async {
    final response = AuthResponse(
      user: UserModel(
        id: 'u1',
        username: 'a@b.com',
        email: 'a@b.com',
        name: 'A',
        createdAt: DateTime.utc(2024),
        updatedAt: DateTime.utc(2024),
      ),
      accessToken: 'jwt',
      refreshToken: '',
      expiresIn: 3600,
    );
    when(() => repo.loginWithOAuth(AuthOAuthProvider.google))
        .thenAnswer((_) async => Right(response));

    final result = await useCase(AuthOAuthProvider.google);

    expect(result.isRight(), true);
    result.fold(
      (_) => fail('expected Right'),
      (r) => expect(r.accessToken, 'jwt'),
    );
  });

  test('OAuthLogin returns Failure on error', () async {
    when(() => repo.loginWithOAuth(AuthOAuthProvider.apple))
        .thenAnswer((_) async => const Left(ServerFailure('x')));

    final result = await useCase(AuthOAuthProvider.apple);

    expect(result.isLeft(), true);
  });
}
