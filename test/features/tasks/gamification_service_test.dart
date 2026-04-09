import 'package:flutter_test/flutter_test.dart';
import 'package:nail_it/features/tasks/domain/entities/gamification_stats.dart';
import 'package:nail_it/features/tasks/domain/services/gamification_service.dart';

void main() {
  test('first completion adds xp and sets streak to 1', () {
    const before = GamificationStats();
    final after = GamificationService.applyTaskCompleted(
      before,
      DateTime(2026, 4, 8, 12),
    );
    expect(after.streakDays, 1);
    expect(after.totalTasksCompleted, 1);
    expect(after.xp, greaterThan(0));
  });

  test('second completion same day does not inflate streak incorrectly', () {
    final day = DateTime(2026, 4, 8, 10);
    final once = GamificationService.applyTaskCompleted(
      const GamificationStats(),
      day,
    );
    final twice = GamificationService.applyTaskCompleted(
      once,
      DateTime(2026, 4, 8, 18),
    );
    expect(twice.streakDays, once.streakDays);
  });
}
