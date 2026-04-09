import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:nail_it/core/routes/routes.dart';
import 'package:nail_it/core/theme/app_colors.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final idx = _selectedIndex(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SalomonBottomBar(
          currentIndex: idx,
          onTap: (i) => _onTap(context, i),
          items: [
            SalomonBottomBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home_rounded),
              title: const Text('Главная'),
              selectedColor: AppColors.teal,
              unselectedColor: scheme.onSurface.withOpacity(0.45),
            ),
            SalomonBottomBarItem(
              icon: const Icon(Icons.check_circle_outline_rounded),
              activeIcon: const Icon(Icons.check_circle_rounded),
              title: const Text('Задачи'),
              selectedColor: AppColors.teal,
              unselectedColor: scheme.onSurface.withOpacity(0.45),
            ),
            SalomonBottomBarItem(
              icon: const Icon(Icons.person_outline_rounded),
              activeIcon: const Icon(Icons.person_rounded),
              title: const Text('Профиль'),
              selectedColor: AppColors.teal,
              unselectedColor: scheme.onSurface.withOpacity(0.45),
            ),
          ],
        ),
      ),
    );
  }

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith(AppRoutes.profile)) return 2;
    if (location.startsWith(AppRoutes.tasks) ||
        location.startsWith(AppRoutes.planningTips)) {
      return 1;
    }
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    HapticFeedback.lightImpact();
    switch (index) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 1:
        context.go(AppRoutes.tasks);
        break;
      case 2:
        context.go(AppRoutes.profile);
        break;
    }
  }
}

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final showNavBar = !location.startsWith(AppRoutes.login) &&
        !location.startsWith(AppRoutes.register);

    return Scaffold(
      body: child,
      bottomNavigationBar: showNavBar ? const BottomNavBar() : null,
    );
  }
}
