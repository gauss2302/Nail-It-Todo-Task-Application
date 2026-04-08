import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nail_it/core/di/injection_container.dart';
import 'package:nail_it/core/services/analytics_service.dart';
import 'package:nail_it/core/services/user_service.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';

/// Runs one-shot side effects after successful authentication (profile sync, analytics).
class AuthSideEffects extends StatefulWidget {
  const AuthSideEffects({super.key, required this.child});

  final Widget child;

  @override
  State<AuthSideEffects> createState() => _AuthSideEffectsState();
}

class _AuthSideEffectsState extends State<AuthSideEffects> {
  String? _lastSyncedUserId;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, next) =>
          next is AuthUnauthenticated ||
          (next is AuthAuthenticated &&
              (prev is! AuthAuthenticated || prev.user.id != next.user.id)),
      listener: (context, state) async {
        if (state is AuthUnauthenticated) {
          _lastSyncedUserId = null;
          return;
        }
        if (state is! AuthAuthenticated) return;
        if (_lastSyncedUserId == state.user.id) return;
        _lastSyncedUserId = state.user.id;

        final userService = sl<UserService>();
        final analytics = sl<AnalyticsService>();

        await userService.syncProfile(
          userId: state.user.id,
          email: state.user.email,
          name: state.user.name,
        );
        await analytics.trackAppOpen(userId: state.user.id);
      },
      child: widget.child,
    );
  }
}
