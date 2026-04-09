import 'package:equatable/equatable.dart';

/// Уровень энергии / сложности момента (для планирования при СДВГ).
enum TaskEnergyLevel {
  low,
  medium,
  high,
}

/// Задача с полями, удобными при СДВГ: один шаг, время, энергия, дедлайн.
class TaskEntity extends Equatable {
  const TaskEntity({
    required this.id,
    required this.title,
    required this.description,
    this.dueAt,
    this.estimatedMinutes,
    required this.completed,
    this.completedAt,
    this.energyLevel = TaskEnergyLevel.medium,
    this.parentTaskId,
    this.nextStepHint,
  });

  final String id;
  final String title;
  final String description;
  final DateTime? dueAt;
  /// Оценка времени — снижает тревогу «не знаю сколько это займёт».
  final int? estimatedMinutes;
  final bool completed;
  final DateTime? completedAt;
  final TaskEnergyLevel energyLevel;
  final String? parentTaskId;
  /// Следующий крошечный шаг (разбиение «большого» на маленькое).
  final String? nextStepHint;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        dueAt,
        estimatedMinutes,
        completed,
        completedAt,
        energyLevel,
        parentTaskId,
        nextStepHint,
      ];
}
