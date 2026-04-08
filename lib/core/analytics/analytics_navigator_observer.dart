import 'package:flutter/widgets.dart';
import 'package:nail_it/core/di/injection_container.dart';
import 'package:nail_it/core/logging/app_logger.dart';
import 'package:nail_it/core/services/analytics_service.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';

/// Logs a [screen_view] analytics event when a named route is shown.
///
/// Requires a single [AuthBloc] instance in GetIt and authenticated user for writes.
class AnalyticsNavigatorObserver extends NavigatorObserver {
  AnalyticsNavigatorObserver({
    AnalyticsService? analytics,
    AppLogger? logger,
  })  : _analytics = analytics ?? sl<AnalyticsService>(),
        _logger = logger ?? sl<AppLogger>();

  final AnalyticsService _analytics;
  final AppLogger _logger;

  String? _screenFromRoute(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name != null && name.isNotEmpty) return name;
    final type = route?.settings.arguments.runtimeType.toString();
    if (type != null && type != 'Null') return type;
    return route?.settings.toString();
  }

  Future<void> _track(String? screen) async {
    if (screen == null || screen.isEmpty) return;
    final authState = sl<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    final result = await _analytics.trackScreen(
      userId: authState.user.id,
      screenName: screen,
    );
    result.fold(
      (f) => _logger.warning('screen_view failed: ${f.message}'),
      (_) {},
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    final screen = _screenFromRoute(route);
    _track(screen);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    final screen = _screenFromRoute(newRoute);
    _track(screen);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    final screen = _screenFromRoute(previousRoute);
    _track(screen);
  }
}
