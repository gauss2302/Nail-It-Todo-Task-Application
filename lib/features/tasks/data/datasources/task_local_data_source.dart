import 'dart:convert';

import 'package:nail_it/core/error/exception.dart';
import 'package:nail_it/core/utils/constants.dart';
import 'package:nail_it/features/tasks/data/models/task_model.dart';
import 'package:nail_it/features/tasks/domain/entities/gamification_stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getTasks();
  Future<void> saveTasks(List<TaskModel> tasks);
  Future<GamificationStats> getGamification();
  Future<void> saveGamification(GamificationStats stats);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  TaskLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      final raw = _prefs.getString(Constants.taskKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<void> saveTasks(List<TaskModel> tasks) async {
    try {
      final encoded =
          jsonEncode(tasks.map((t) => t.toJson()).toList());
      await _prefs.setString(Constants.taskKey, encoded);
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<GamificationStats> getGamification() async {
    try {
      final raw = _prefs.getString(Constants.gamificationKey);
      if (raw == null || raw.isEmpty) {
        return const GamificationStats();
      }
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return GamificationStats(
        xp: m['xp'] as int? ?? 0,
        totalTasksCompleted: m['totalTasksCompleted'] as int? ?? 0,
        streakDays: m['streakDays'] as int? ?? 0,
        lastCompletionDate: m['lastCompletionDate'] != null
            ? DateTime.tryParse(m['lastCompletionDate'] as String)
            : null,
      );
    } catch (e) {
      return const GamificationStats();
    }
  }

  @override
  Future<void> saveGamification(GamificationStats stats) async {
    final map = {
      'xp': stats.xp,
      'totalTasksCompleted': stats.totalTasksCompleted,
      'streakDays': stats.streakDays,
      'lastCompletionDate': stats.lastCompletionDate?.toIso8601String(),
    };
    await _prefs.setString(Constants.gamificationKey, jsonEncode(map));
  }
}
