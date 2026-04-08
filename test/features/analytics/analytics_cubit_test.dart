import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nail_it/core/services/analytics_service.dart';
import 'package:nail_it/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:nail_it/features/auth/domain/entities/user.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';

class _MockAnalytics extends Mock implements AnalyticsService {}

class _MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  final getIt = GetIt.instance;

  setUp(() {
    getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  blocTest<AnalyticsCubit, AnalyticsState>(
    'trackAction emits failure when not signed in',
    build: () {
      final auth = _MockAuthBloc();
      final analytics = _MockAnalytics();
      when(() => auth.state).thenReturn(AuthUnauthenticated());
      getIt.registerSingleton<AuthBloc>(auth);
      return AnalyticsCubit(analytics: analytics);
    },
    act: (c) => c.trackAction(name: 'tap'),
    expect: () => [
      const AnalyticsFailure('Not signed in'),
      const AnalyticsIdle(),
    ],
  );

  blocTest<AnalyticsCubit, AnalyticsState>(
    'trackAction succeeds when signed in',
    build: () {
      final auth = _MockAuthBloc();
      final analytics = _MockAnalytics();
      when(() => auth.state).thenReturn(
        AuthAuthenticated(
          user: User(
            id: 'u1',
            username: 'a',
            email: 'a@b.com',
            name: 'A',
            createdAt: DateTime.utc(2024),
            updatedAt: DateTime.utc(2024),
          ),
        ),
      );
      when(
        () => analytics.trackAction(
          userId: 'u1',
          name: 'tap',
          properties: null,
        ),
      ).thenAnswer((_) async => const Right(null));
      getIt.registerSingleton<AuthBloc>(auth);
      return AnalyticsCubit(analytics: analytics);
    },
    act: (c) => c.trackAction(name: 'tap'),
    expect: () => [
      const AnalyticsLoading(),
      const AnalyticsSuccess(),
      const AnalyticsIdle(),
    ],
  );
}
