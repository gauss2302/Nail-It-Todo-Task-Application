import 'package:nail_it/features/tasks/domain/entities/task_entity.dart';

class TaskModel extends TaskEntity {
  TaskModel({
    required super.id,
    required super.title,
    required super.description,
    super.dueAt,
    super.estimatedMinutes,
    super.completed = false,
    super.completedAt,
    super.energyLevel = TaskEnergyLevel.medium,
    super.parentTaskId,
    super.nextStepHint,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      dueAt: json['dueAt'] != null
          ? DateTime.tryParse(json['dueAt'] as String)
          : null,
      estimatedMinutes: json['estimatedMinutes'] as int?,
      completed: json['completed'] as bool? ?? false,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      energyLevel: _parseEnergy(json['energyLevel'] as String?),
      parentTaskId: json['parentTaskId'] as String?,
      nextStepHint: json['nextStepHint'] as String?,
    );
  }

  static TaskEnergyLevel _parseEnergy(String? v) {
    switch (v) {
      case 'low':
        return TaskEnergyLevel.low;
      case 'high':
        return TaskEnergyLevel.high;
      default:
        return TaskEnergyLevel.medium;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueAt': dueAt?.toIso8601String(),
      'estimatedMinutes': estimatedMinutes,
      'completed': completed,
      'completedAt': completedAt?.toIso8601String(),
      'energyLevel': energyLevel.name,
      'parentTaskId': parentTaskId,
      'nextStepHint': nextStepHint,
    };
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueAt,
    int? estimatedMinutes,
    bool? completed,
    DateTime? completedAt,
    TaskEnergyLevel? energyLevel,
    String? parentTaskId,
    String? nextStepHint,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueAt: dueAt ?? this.dueAt,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      completed: completed ?? this.completed,
      completedAt: completedAt ?? this.completedAt,
      energyLevel: energyLevel ?? this.energyLevel,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      nextStepHint: nextStepHint ?? this.nextStepHint,
    );
  }
}
