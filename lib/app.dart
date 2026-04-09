import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nail_it/core/bootstrap/auth_side_effects.dart';
import 'package:nail_it/core/di/injection_container.dart' as di;
import 'package:nail_it/core/routing/go_router_refresh.dart';
import 'package:nail_it/core/theme/theme.dart';
import 'package:nail_it/core/theme/theme_cubit/theme_cubit.dart';
import 'package:nail_it/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nail_it/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:nail_it/router.dart';

/// Root widget: theme, auth, and [GoRouter] with auth-aware redirects.
class NailItApp extends StatefulWidget {
  const NailItApp({super.key});

  @override
  State<NailItApp> createState() => _NailItAppState();
}

class _NailItAppState extends State<NailItApp> {
  late final GoRouterRefreshStream _routerRefresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final authBloc = di.sl<AuthBloc>();
    _routerRefresh = GoRouterRefreshStream(authBloc.stream);
    _router = AppRouter(refreshListenable: _routerRefresh).router;
  }

  @override
  void dispose() {
    _routerRefresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      Bloc.observer = _DebugBlocObserver();
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<ThemeCubit>()),
        BlocProvider.value(
          value: di.sl<AuthBloc>()..add(AuthCheckRequested()),
        ),
        BlocProvider.value(value: di.sl<AnalyticsCubit>()),
        BlocProvider.value(value: di.sl<TaskBloc>()),
      ],
      child: AuthSideEffects(
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              title: 'Nail IT',
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}

class _DebugBlocObserver extends BlocObserver {
  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    debugPrint('onTransition -- ${bloc.runtimeType}, $transition');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    debugPrint('onError -- ${bloc.runtimeType}, $error');
    super.onError(bloc, error, stackTrace);
  }
}
