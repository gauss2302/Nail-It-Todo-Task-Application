import 'package:nail_it/features/tasks/domain/entities/gamification_stats.dart';

/// Начисление XP и серии: предсказуемые маленькие награды, серия без «штрафов» в логике.
class GamificationService {
  static const int baseXpPerTask = 15;
  static const int streakBonusPerDay = 5;

  /// После выполнения задачи: XP + обновление серии (первый раз за день влияет на серию).
  static GamificationStats applyTaskCompleted(
    GamificationStats current,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final last = current.lastCompletionDate;

    var newStreak = current.streakDays;
    if (last == null) {
      newStreak = 1;
    } else {
      final lastDay = DateTime(last.year, last.month, last.day);
      if (lastDay == today) {
        newStreak = current.streakDays < 1 ? 1 : current.streakDays;
      } else {
        final diff = today.difference(lastDay).inDays;
        if (diff == 1) {
          newStreak = current.streakDays + 1;
        } else {
          newStreak = 1;
        }
      }
    }

    final streakBonus =
        streakBonusPerDay * (newStreak.clamp(1, 7));
    final gained = baseXpPerTask + streakBonus;

    return current.copyWith(
      xp: current.xp + gained,
      totalTasksCompleted: current.totalTasksCompleted + 1,
      streakDays: newStreak,
      lastCompletionDate: today,
    );
  }
}
