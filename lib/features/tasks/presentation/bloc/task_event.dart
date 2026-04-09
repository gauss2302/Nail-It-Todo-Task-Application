part of 'task_bloc.dart';

sealed class TaskEvent extends Equatable {
  const TaskEvent();
  @override
  List<Object?> get props => [];
}

class TaskLoadRequested extends TaskEvent {
  const TaskLoadRequested();
}

class TaskAdded extends TaskEvent {
  const TaskAdded(this.task);
  final TaskModel task;
  @override
  List<Object?> get props => [task];
}

class TaskToggled extends TaskEvent {
  const TaskToggled(this.taskId);
  final String taskId;
  @override
  List<Object?> get props => [taskId];
}

class TaskDeleted extends TaskEvent {
  const TaskDeleted(this.taskId);
  final String taskId;
  @override
  List<Object?> get props => [taskId];
}

class TaskUpdated extends TaskEvent {
  const TaskUpdated(this.task);
  final TaskModel task;
  @override
  List<Object?> get props => [task];
}
