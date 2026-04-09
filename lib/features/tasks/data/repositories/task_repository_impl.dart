import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:nail_it/features/tasks/data/models/task_model.dart';
import 'package:nail_it/features/tasks/domain/entities/gamification_stats.dart';
import 'package:nail_it/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl({required TaskLocalDataSource local})
      : _local = local;

  final TaskLocalDataSource _local;

  @override
  Future<Either<Failure, List<TaskModel>>> loadTasks() async {
    try {
      final list = await _local.getTasks();
      return Right(list);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveAll(List<TaskModel> tasks) async {
    try {
      await _local.saveTasks(tasks);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, GamificationStats>> loadGamification() async {
    try {
      return Right(await _local.getGamification());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveGamification(GamificationStats stats) async {
    try {
      await _local.saveGamification(stats);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
