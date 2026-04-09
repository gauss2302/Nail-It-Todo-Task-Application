import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:nail_it/core/routes/routes.dart';
import 'package:nail_it/core/theme/app_colors.dart';
import 'package:nail_it/core/widgets/appbar.dart';
import 'package:nail_it/core/widgets/drawer.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nail_it/features/tasks/domain/entities/gamification_stats.dart';
import 'package:nail_it/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:nail_it/shared/widgets/profile_avatar.dart';

class MyHomeScreen extends StatelessWidget {
  const MyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: const UpperBar(appbartitle: 'Today'),
      drawer: const DrawerMenu(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AuthAuthenticated) {
              return _AuthenticatedHome(state: state);
            }
            if (state is AuthFailure) {
              return _ErrorBody(message: state.message);
            }
            return const _LoginPrompt();
          },
        ),
      ),
    );
  }
}

class _AuthenticatedHome extends StatelessWidget {
  const _AuthenticatedHome({required this.state});

  final AuthAuthenticated state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeroCard(state: state)
            .animate()
            .fadeIn(duration: 350.ms, curve: Curves.easeOutCubic)
            .slideY(begin: 0.06, end: 0),
        const SizedBox(height: 20),
        BlocBuilder<TaskBloc, TaskState>(
          builder: (context, taskState) {
            if (taskState is! TaskLoaded) {
              return const SizedBox(
                height: 72,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final stats = taskState.stats;
            final open = taskState.openTasks.take(3).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MiniXpRow(stats: stats)
                    .animate()
                    .fadeIn(delay: 80.ms, duration: 300.ms),
                const SizedBox(height: 20),
                Text(
                  'Ближайшие задачи',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                ),
                const SizedBox(height: 10),
                if (open.isEmpty)
                  Text(
                    'Пока пусто — откройте «Задачи» и добавьте один маленький шаг.',
                    style: TextStyle(
                      color: scheme.onSurface.withOpacity(0.6),
                      height: 1.4,
                    ),
                  )
                else
                  ...open.asMap().entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Slidable(
                            key: ValueKey(e.value.id),
                            endActionPane: ActionPane(
                              motion: const DrawerMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (_) => context
                                      .read<TaskBloc>()
                                      .add(TaskDeleted(e.value.id)),
                                  backgroundColor: AppColors.rose,
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete_outline_rounded,
                                  label: 'Удалить',
                                ),
                              ],
                            ),
                            child: Material(
                              color: scheme.surface,
                              borderRadius: BorderRadius.circular(14),
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                leading: Icon(
                                  Icons.radio_button_unchecked_rounded,
                                  color: AppColors.teal,
                                ),
                                title: Text(
                                  e.value.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: e.value.nextStepHint != null
                                    ? Text(
                                        'Шаг: ${e.value.nextStepHint}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      )
                                    : null,
                                onTap: () => context.go(AppRoutes.tasks),
                              ),
                            ),
                          )
                              .animate()
                              .fadeIn(
                                delay: (100 + e.key * 60).ms,
                                duration: 280.ms,
                              )
                              .slideX(begin: 0.03, end: 0),
                        ),
                      ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.push(AppRoutes.planningTips),
                        child: const Text('Как планировать'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => context.go(AppRoutes.tasks),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.teal,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Задачи'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MiniXpRow extends StatelessWidget {
  const _MiniXpRow({required this.stats});

  final GamificationStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppColors.teal.withOpacity(0.12),
        border: Border.all(color: AppColors.teal.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.stars_rounded, color: AppColors.teal),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Уровень ${stats.level} · ${stats.xp} XP · серия ${stats.streakDays} дн.',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.state});

  final AuthAuthenticated state;

  @override
  Widget build(BuildContext context) {
    final name = state.user.name.isNotEmpty
        ? state.user.name
        : state.user.username;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            AppColors.teal,
            AppColors.ink.withOpacity(0.92),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          ProfileAvatar(
            name: state.user.name,
            username: state.user.username,
            avatarFileId: state.user.avatarFileId,
            radius: 36,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  state.user.email,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(
            Icons.waving_hand_rounded,
            color: AppColors.sand,
            size: 28,
          ),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded, size: 64, color: AppColors.rose),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () =>
                context.read<AuthBloc>().add(AuthCheckRequested()),
            child: const Text('Retry'),
          ),
          TextButton(
            onPressed: () => context.go(AppRoutes.login),
            child: const Text('Back to login'),
          ),
        ],
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 72,
            color: AppColors.teal.withOpacity(0.75),
          ),
          const SizedBox(height: 16),
          const Text(
            'Sign in to see your dashboard',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => context.go(AppRoutes.login),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            ),
            child: const Text('Go to login'),
          ),
        ],
      ),
    );
  }
}
