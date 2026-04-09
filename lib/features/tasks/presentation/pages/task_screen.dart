import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nail_it/core/routes/routes.dart';
import 'package:nail_it/core/theme/app_colors.dart';
import 'package:nail_it/core/widgets/appbar.dart';
import 'package:nail_it/features/tasks/data/models/task_model.dart';
import 'package:nail_it/features/tasks/domain/entities/gamification_stats.dart';
import 'package:nail_it/features/tasks/domain/entities/task_entity.dart';
import 'package:nail_it/features/tasks/presentation/bloc/task_bloc.dart';

class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UpperBar(appbartitle: 'Задачи'),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading || state is TaskInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TaskFailure) {
            return Center(child: Text(state.message));
          }
          if (state is TaskLoaded) {
            return _TaskBody(loaded: state);
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Задача'),
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _openAddSheet(BuildContext context) {
    final bloc = context.read<TaskBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _AddTaskSheet(
        onSubmit: (task) {
          bloc.add(TaskAdded(task));
          Navigator.pop(ctx);
        },
        newId: bloc.newId,
      ),
    );
  }
}

class _TaskBody extends StatelessWidget {
  const _TaskBody({required this.loaded});

  final TaskLoaded loaded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final open = loaded.openTasks;
    final done = loaded.doneTasks;
    final stats = loaded.stats;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<TaskBloc>().add(const TaskLoadRequested());
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          _GamificationCard(stats: stats)
              .animate()
              .fadeIn(duration: 350.ms)
              .slideY(begin: 0.04, end: 0),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.planningTips),
            icon: const Icon(Icons.psychology_alt_outlined),
            label: const Text('Как планировать при СДВГ'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.teal,
              side: BorderSide(color: AppColors.teal.withOpacity(0.5)),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Сегодня',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          if (open.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Нет открытых задач. Добавьте одну — начните с маленького шага.',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurface.withOpacity(0.6)),
              ),
            )
          else
            ...open.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TaskTile(
                      task: e.value,
                      index: e.key,
                    ),
                  ),
                ),
          if (done.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Готово',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface.withOpacity(0.65),
                  ),
            ),
            const SizedBox(height: 8),
            ...done.map(
              (t) => Opacity(
                opacity: 0.75,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _TaskTile(task: t, index: 0, compact: true),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GamificationCard extends StatelessWidget {
  const _GamificationCard({required this.stats});

  final GamificationStats stats;

  @override
  Widget build(BuildContext context) {
    final progress = stats.xpIntoLevel / stats.xpForNextLevel;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [
            AppColors.teal.withOpacity(0.9),
            AppColors.ink.withOpacity(0.92),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.military_tech_rounded, color: AppColors.sand),
              const SizedBox(width: 8),
              Text(
                'Уровень ${stats.level}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded,
                      color: AppColors.rose, size: 22),
                  const SizedBox(width: 4),
                  Text(
                    '${stats.streakDays} дн.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Очки: ${stats.xp} · выполнено: ${stats.totalTasksCompleted}',
            style: TextStyle(color: Colors.white.withOpacity(0.88), fontSize: 13),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.white24,
              color: AppColors.sand,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'До уровня ${stats.level + 1}: ${stats.xpForNextLevel - stats.xpIntoLevel} XP',
            style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.index,
    this.compact = false,
  });

  final TaskModel task;
  final int index;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (!task.completed) {
            context.read<TaskBloc>().add(TaskToggled(task.id));
          }
        },
        onLongPress: () {
          _confirmDelete(context, task.id);
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: task.completed,
                activeColor: AppColors.teal,
                onChanged: (_) {
                  context.read<TaskBloc>().add(TaskToggled(task.id));
                },
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 15 : 16,
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.completed
                            ? scheme.onSurface.withOpacity(0.45)
                            : scheme.onSurface,
                      ),
                    ),
                    if (task.nextStepHint != null &&
                        task.nextStepHint!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Шаг: ${task.nextStepHint}',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.teal.withOpacity(0.95),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (task.estimatedMinutes != null)
                          _Chip(
                            Icons.schedule,
                            '${task.estimatedMinutes} мин',
                          ),
                        _Chip(Icons.bolt, _energyLabel(task.energyLevel)),
                        if (task.dueAt != null)
                          _Chip(
                            Icons.event,
                            _formatDue(task.dueAt!),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (50 * index).ms, duration: 280.ms)
        .slideX(begin: 0.02, end: 0);
  }

  String _energyLabel(TaskEnergyLevel e) {
    switch (e) {
      case TaskEnergyLevel.low:
        return 'низкая энергия';
      case TaskEnergyLevel.medium:
        return 'средняя';
      case TaskEnergyLevel.high:
        return 'высокая';
    }
  }

  String _formatDue(DateTime d) {
    return '${d.day}.${d.month} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить задачу?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              context.read<TaskBloc>().add(TaskDeleted(id));
              Navigator.pop(ctx);
            },
            child: Text('Удалить', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.ink.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.ink.withOpacity(0.7)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _AddTaskSheet extends StatefulWidget {
  const _AddTaskSheet({
    required this.onSubmit,
    required this.newId,
  });

  final void Function(TaskModel task) onSubmit;
  final String Function() newId;

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _step = TextEditingController();
  int? _minutes = 15;
  TaskEnergyLevel _energy = TaskEnergyLevel.medium;
  DateTime? _due;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Новая задача',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Один заголовок и при желании — первый шаг. Остальное по желанию.',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Название *',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _step,
              decoration: const InputDecoration(
                labelText: 'Следующий крошечный шаг',
                hintText: 'Например: открыть файл',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              decoration: const InputDecoration(
                labelText: 'Заметки (необязательно)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              value: _minutes,
              decoration: const InputDecoration(
                labelText: 'Сколько минут займёт?',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 5, child: Text('5 мин')),
                DropdownMenuItem(value: 15, child: Text('15 мин')),
                DropdownMenuItem(value: 25, child: Text('25 мин (помодоро)')),
                DropdownMenuItem(value: 45, child: Text('45 мин')),
                DropdownMenuItem(value: null, child: Text('Не знаю')),
              ],
              onChanged: (v) => setState(() => _minutes = v),
            ),
            const SizedBox(height: 12),
            Text(
              'Энергия сейчас',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            SegmentedButton<TaskEnergyLevel>(
              segments: const [
                ButtonSegment(
                  value: TaskEnergyLevel.low,
                  label: Text('Низкая'),
                  icon: Icon(Icons.battery_1_bar_rounded),
                ),
                ButtonSegment(
                  value: TaskEnergyLevel.medium,
                  label: Text('Средняя'),
                  icon: Icon(Icons.battery_3_bar_rounded),
                ),
                ButtonSegment(
                  value: TaskEnergyLevel.high,
                  label: Text('Высокая'),
                  icon: Icon(Icons.battery_full_rounded),
                ),
              ],
              selected: {_energy},
              onSelectionChanged: (s) =>
                  setState(() => _energy = s.first),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _due ?? DateTime.now(),
                  firstDate: DateTime.now().subtract(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (d == null) return;
                if (!context.mounted) return;
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_due ?? DateTime.now()),
                );
                if (t == null) return;
                setState(() {
                  _due = DateTime(d.year, d.month, d.day, t.hour, t.minute);
                });
              },
              icon: const Icon(Icons.event),
              label: Text(
                _due == null
                    ? 'Срок (необязательно)'
                    : 'Срок: ${_due!.day}.${_due!.month} ${ _due!.hour}:${_due!.minute.toString().padLeft(2,'0')}',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                final title = _title.text.trim();
                if (title.isEmpty) return;
                widget.onSubmit(
                  TaskModel(
                    id: widget.newId(),
                    title: title,
                    description: _desc.text.trim(),
                    nextStepHint:
                        _step.text.trim().isEmpty ? null : _step.text.trim(),
                    estimatedMinutes: _minutes,
                    energyLevel: _energy,
                    dueAt: _due,
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
