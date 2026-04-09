import 'package:equatable/equatable.dart';

/// XP, уровень и серия дней для мягкой мотивации (без наказаний за пропуски в UI).
class GamificationStats extends Equatable {
  const GamificationStats({
    this.xp = 0,
    this.totalTasksCompleted = 0,
    this.streakDays = 0,
    this.lastCompletionDate,
  });

  final int xp;
  final int totalTasksCompleted;
  /// Подряд календарных дней, когда была хотя бы одна выполненная задача.
  final int streakDays;
  final DateTime? lastCompletionDate;

  int get level => (xp ~/ 100) + 1;
  int get xpIntoLevel => xp % 100;
  int get xpForNextLevel => 100;

  GamificationStats copyWith({
    int? xp,
    int? totalTasksCompleted,
    int? streakDays,
    DateTime? lastCompletionDate,
  }) {
    return GamificationStats(
      xp: xp ?? this.xp,
      totalTasksCompleted: totalTasksCompleted ?? this.totalTasksCompleted,
      streakDays: streakDays ?? this.streakDays,
      lastCompletionDate: lastCompletionDate ?? this.lastCompletionDate,
    );
  }

  @override
  List<Object?> get props => [xp, totalTasksCompleted, streakDays, lastCompletionDate];
}
