import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nail_it/core/di/injection_container.dart';
import 'package:nail_it/core/routes/routes.dart';
import 'package:nail_it/core/services/user_service.dart';
import 'package:nail_it/core/theme/app_colors.dart';
import 'package:nail_it/core/widgets/appbar.dart';
import 'package:nail_it/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nail_it/features/user/presentation/cubit/profile_upload_cubit.dart';
import 'package:nail_it/shared/widgets/profile_avatar.dart';

class MyProfilePage extends StatelessWidget {
  const MyProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UpperBar(appbartitle: 'Profile'),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AuthAuthenticated) {
            return BlocProvider(
              create: (_) => sl<ProfileUploadCubit>(),
              child: _ProfileBody(state: state),
            );
          }
          return _Unauthenticated(onLogin: () => context.go(AppRoutes.login));
        },
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.state});

  final AuthAuthenticated state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocConsumer<ProfileUploadCubit, ProfileUploadState>(
      listener: (context, uploadState) async {
        if (uploadState is ProfileUploadSuccess) {
          final userService = sl<UserService>();
          await userService.syncProfile(
            userId: state.user.id,
            email: state.user.email,
            name: state.user.name,
            avatarFileId: uploadState.fileId,
          );
          if (context.mounted) {
            context.read<AnalyticsCubit>().trackAction(
                  name: 'profile_photo_uploaded',
                  properties: {'fileId': uploadState.fileId},
                );
            context.read<AuthBloc>().add(AuthRefreshUserRequested());
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Photo saved')),
            );
            context.read<ProfileUploadCubit>().reset();
          }
        } else if (uploadState is ProfileUploadFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(uploadState.message),
              backgroundColor: scheme.error,
            ),
          );
        }
      },
      builder: (context, uploadState) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderCard(
                state: state,
                uploadState: uploadState,
              )
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .scale(
                    begin: const Offset(0.98, 0.98),
                    end: Offset.zero,
                    curve: Curves.easeOutCubic,
                  ),
              const SizedBox(height: 24),
              _SectionTitle(
                title: 'Account',
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 10),
              _AnimatedTile(
                delay: 80.ms,
                child: _SettingsTile(
                  icon: Icons.badge_outlined,
                  label: 'Edit profile',
                  onTap: () {},
                ),
              ),
              _AnimatedTile(
                delay: 140.ms,
                child: _SettingsTile(
                  icon: Icons.lock_outline_rounded,
                  label: 'Password',
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 20),
              _SectionTitle(
                title: 'App',
                icon: Icons.tune_rounded,
              ),
              const SizedBox(height: 10),
              _AnimatedTile(
                delay: 200.ms,
                child: _SettingsTile(
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  onTap: () {},
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () {
                  context.read<AuthBloc>().add(AuthLogoutRequested());
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign out'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.rose.withOpacity(0.15),
                  foregroundColor: AppColors.rose,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 260.ms)
                  .shimmer(delay: 800.ms, duration: 1400.ms, color: Colors.white24),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.state,
    required this.uploadState,
  });

  final AuthAuthenticated state;
  final ProfileUploadState uploadState;

  @override
  Widget build(BuildContext context) {
    final name = state.user.name.isNotEmpty
        ? state.user.name
        : state.user.username;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            AppColors.teal,
            AppColors.ink.withOpacity(0.94),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ProfileAvatar(
                key: ValueKey(state.user.avatarFileId ?? 'no-avatar'),
                name: state.user.name,
                username: state.user.username,
                avatarFileId: state.user.avatarFileId,
                radius: 44,
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Material(
                  color: AppColors.sand,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: uploadState is ProfileUploadLoading
                        ? null
                        : () => context
                            .read<ProfileUploadCubit>()
                            .pickAndUploadAvatar(state.user.id),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: uploadState is ProfileUploadLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.ink,
                              ),
                            )
                          : const Icon(
                              Icons.camera_alt_rounded,
                              size: 18,
                              color: AppColors.ink,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.user.email,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.88),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.teal),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _AnimatedTile extends StatelessWidget {
  const _AnimatedTile({
    required this.delay,
    required this.child,
  });

  final Duration delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: child
          .animate()
          .fadeIn(delay: delay, duration: 320.ms)
          .slideX(
            begin: 0.03,
            end: 0,
            delay: delay,
            duration: 320.ms,
            curve: Curves.easeOutCubic,
          ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.teal.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.teal, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurface.withOpacity(0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Unauthenticated extends StatelessWidget {
  const _Unauthenticated({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_circle_outlined,
              size: 88,
              color: AppColors.teal.withOpacity(0.65),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sign in to manage your profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onLogin,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}
