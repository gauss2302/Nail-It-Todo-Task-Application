import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:nail_it/core/di/injection_container.dart';
import 'package:nail_it/core/services/analytics_service.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';

part 'analytics_state.dart';

/// Explicit user-action and error analytics (screen views use [AnalyticsNavigatorObserver]).
class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit({AnalyticsService? analytics})
      : _analytics = analytics ?? sl<AnalyticsService>(),
        super(const AnalyticsIdle());

  final AnalyticsService _analytics;

  String? get _userId {
    final s = sl<AuthBloc>().state;
    if (s is AuthAuthenticated) return s.user.id;
    return null;
  }

  Future<void> trackAction({
    required String name,
    Map<String, dynamic>? properties,
  }) async {
    final uid = _userId;
    if (uid == null) {
      emit(const AnalyticsFailure('Not signed in'));
      emit(const AnalyticsIdle());
      return;
    }

    emit(const AnalyticsLoading());
    final result = await _analytics.trackAction(
      userId: uid,
      name: name,
      properties: properties,
    );
    result.fold(
      (f) => emit(AnalyticsFailure(f.message)),
      (_) => emit(const AnalyticsSuccess()),
    );
    emit(const AnalyticsIdle());
  }

  Future<void> trackError({
    required String message,
    String? context,
  }) async {
    final uid = _userId;
    if (uid == null) return;

    emit(const AnalyticsLoading());
    final result = await _analytics.trackError(
      userId: uid,
      message: message,
      context: context,
    );
    result.fold(
      (f) => emit(AnalyticsFailure(f.message)),
      (_) => emit(const AnalyticsSuccess()),
    );
    emit(const AnalyticsIdle());
  }
}
