import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:nail_it/features/tasks/data/models/task_model.dart';
import 'package:nail_it/features/tasks/domain/entities/gamification_stats.dart'
    show GamificationStats;
import 'package:nail_it/features/tasks/domain/repositories/task_repository.dart';
import 'package:nail_it/features/tasks/domain/services/gamification_service.dart';
import 'package:uuid/uuid.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc({required TaskRepository repository})
      : _repository = repository,
        super(const TaskInitial()) {
    on<TaskLoadRequested>(_onLoad);
    on<TaskAdded>(_onAdd);
    on<TaskToggled>(_onToggle);
    on<TaskDeleted>(_onDelete);
    on<TaskUpdated>(_onUpdate);
  }

  final TaskRepository _repository;
  static const _uuid = Uuid();

  Future<void> _onLoad(
    TaskLoadRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());
    final tasksResult = await _repository.loadTasks();
    final statsResult = await _repository.loadGamification();

    final tasks = tasksResult.fold((_) => <TaskModel>[], (r) => r);
    final stats = statsResult.fold((_) => const GamificationStats(), (r) => r);

    emit(TaskLoaded(tasks: tasks, stats: stats));
  }

  Future<void> _onAdd(TaskAdded event, Emitter<TaskState> emit) async {
    final s = state;
    if (s is! TaskLoaded) return;

    final next = [...s.tasks, event.task];
    final save = await _repository.saveAll(next);
    await save.fold(
      (f) async => emit(TaskFailure(f.message)),
      (_) async => emit(TaskLoaded(tasks: next, stats: s.stats)),
    );
  }

  Future<void> _onToggle(TaskToggled event, Emitter<TaskState> emit) async {
    final s = state;
    if (s is! TaskLoaded) return;

    final now = DateTime.now();
    var newStats = s.stats;
    final next = s.tasks.map((t) {
      if (t.id != event.taskId) return t;
      final done = !t.completed;
      if (done) {
        newStats = GamificationService.applyTaskCompleted(newStats, now);
      }
      return t.copyWith(
        completed: done,
        completedAt: done ? now : null,
      );
    }).toList();

    final saveTasks = await _repository.saveAll(next);
    await saveTasks.fold(
      (f) async => emit(TaskFailure(f.message)),
      (_) async {
        final g = await _repository.saveGamification(newStats);
        g.fold(
          (f) => emit(TaskFailure(f.message)),
          (_) => emit(TaskLoaded(tasks: next, stats: newStats)),
        );
      },
    );
  }

  Future<void> _onDelete(TaskDeleted event, Emitter<TaskState> emit) async {
    final s = state;
    if (s is! TaskLoaded) return;

    final next = s.tasks.where((t) => t.id != event.taskId).toList();
    final save = await _repository.saveAll(next);
    await save.fold(
      (f) async => emit(TaskFailure(f.message)),
      (_) async => emit(TaskLoaded(tasks: next, stats: s.stats)),
    );
  }

  Future<void> _onUpdate(TaskUpdated event, Emitter<TaskState> emit) async {
    final s = state;
    if (s is! TaskLoaded) return;

    final next = s.tasks
        .map((t) => t.id == event.task.id ? event.task : t)
        .toList();
    final save = await _repository.saveAll(next);
    await save.fold(
      (f) async => emit(TaskFailure(f.message)),
      (_) async => emit(TaskLoaded(tasks: next, stats: s.stats)),
    );
  }

  String newId() => _uuid.v4();
}
