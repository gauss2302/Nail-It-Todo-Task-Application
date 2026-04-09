part of 'task_bloc.dart';

sealed class TaskState extends Equatable {
  const TaskState();
  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {
  const TaskInitial();
}

class TaskLoading extends TaskState {
  const TaskLoading();
}

class TaskLoaded extends TaskState {
  const TaskLoaded({
    required this.tasks,
    required this.stats,
  });

  final List<TaskModel> tasks;
  final GamificationStats stats;

  List<TaskModel> get openTasks =>
      tasks.where((t) => !t.completed).toList()
        ..sort(_sortByDue);

  List<TaskModel> get doneTasks =>
      tasks.where((t) => t.completed).toList()
        ..sort((a, b) => (b.completedAt ?? DateTime(1970))
            .compareTo(a.completedAt ?? DateTime(1970)));

  static int _sortByDue(TaskModel a, TaskModel b) {
    if (a.dueAt == null && b.dueAt == null) return 0;
    if (a.dueAt == null) return 1;
    if (b.dueAt == null) return -1;
    return a.dueAt!.compareTo(b.dueAt!);
  }

  @override
  List<Object?> get props => [tasks, stats];
}

class TaskFailure extends TaskState {
  const TaskFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
