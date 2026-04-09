import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:nail_it/core/routes/routes.dart';
import 'package:nail_it/core/theme/app_colors.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nail_it/shared/widgets/profile_avatar.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
      ),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              _buildDrawerHeader(context, state),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        MingCute.home_3_fill,
                        size: 24,
                        color: scheme.primary,
                      ),
                      title: const Text('Home'),
                      onTap: () {
                        context.go(AppRoutes.home);
                        Navigator.pop(context);
                      },
                    ),
                    if (state is AuthAuthenticated) ...[
                      ListTile(
                        leading: Icon(
                          MingCute.task_2_fill,
                          size: 24,
                          color: scheme.primary,
                        ),
                        title: const Text('Задачи'),
                        onTap: () {
                          context.go(AppRoutes.tasks);
                          Navigator.pop(context);
                        },
                      ),
                      ListTile(
                        leading: Icon(
                          MingCute.add_circle_fill,
                          size: 24,
                          color: scheme.primary,
                        ),
                        title: const Text('Советы по планированию'),
                        onTap: () {
                          context.go(AppRoutes.planningTips);
                          Navigator.pop(context);
                        },
                      ),
                    ],
                    ListTile(
                      leading: Icon(
                        MingCute.profile_fill,
                        size: 24,
                        color: scheme.primary,
                      ),
                      title: const Text('Profile'),
                      onTap: () {
                        context.go(AppRoutes.profile);
                        Navigator.pop(context);
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        MingCute.settings_1_fill,
                        size: 24,
                        color: scheme.primary,
                      ),
                      title: const Text('Settings'),
                      onTap: () {
                        context.go(AppRoutes.home);
                        Navigator.pop(context);
                      },
                    ),
                    const Divider(),
                    if (state is AuthAuthenticated)
                      ListTile(
                        leading: const Icon(
                          MingCute.exit_fill,
                          size: 24,
                          color: AppColors.rose,
                        ),
                        title: Text(
                          'Logout',
                          style: TextStyle(color: scheme.error),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          context.read<AuthBloc>().add(AuthLogoutRequested());
                        },
                      )
                    else
                      ListTile(
                        leading: Icon(
                          MingCute.entrance_fill,
                          size: 24,
                          color: scheme.primary,
                        ),
                        title: const Text('Login'),
                        onTap: () {
                          Navigator.pop(context);
                          context.go(AppRoutes.login);
                        },
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context, AuthState state) {
    if (state is AuthAuthenticated) {
      return UserAccountsDrawerHeader(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.teal, AppColors.ink],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        currentAccountPicture: ProfileAvatar(
          name: state.user.name,
          username: state.user.username,
          avatarFileId: state.user.avatarFileId,
          radius: 36,
        ),
        accountName: Text(
          state.user.name.isNotEmpty ? state.user.name : state.user.username,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        accountEmail: Text(state.user.email),
      );
    }

    return DrawerHeader(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.teal, AppColors.ink],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Nail It',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Stay on top of your day',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
