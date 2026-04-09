import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/features/tasks/data/models/task_model.dart';
import 'package:nail_it/features/tasks/domain/entities/gamification_stats.dart';

abstract class TaskRepository {
  Future<Either<Failure, List<TaskModel>>> loadTasks();
  Future<Either<Failure, void>> saveAll(List<TaskModel> tasks);
  Future<Either<Failure, GamificationStats>> loadGamification();
  Future<Either<Failure, void>> saveGamification(GamificationStats stats);
}
