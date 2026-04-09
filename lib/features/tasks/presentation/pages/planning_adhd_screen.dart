import 'package:flutter/material.dart';
import 'package:nail_it/core/theme/app_colors.dart';
import 'package:nail_it/core/widgets/appbar.dart';

/// Принципы планирования с учётом СДВГ (без медицинских диагнозов в UI — ориентиры для саморегуляции).
class PlanningAdhdScreen extends StatelessWidget {
  const PlanningAdhdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UpperBar(appbartitle: 'Как планировать'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _TipCard(
            icon: Icons.bolt_rounded,
            color: AppColors.sand,
            title: 'Один следующий шаг',
            body:
                'Большая задача «зависает». Записывайте только первый крошечный шаг '
                '(открыть документ, написать одно предложение). Остальное — потом.',
          ),
          _TipCard(
            icon: Icons.timer_outlined,
            color: AppColors.teal,
            title: 'Время, а не «когда-нибудь»',
            body:
                'Оцените задачу в минутах. Даже грубо — это снижает тревогу и помогает выбрать, '
                'что реально уместится в сейчас.',
          ),
          _TipCard(
            icon: Icons.energy_savings_leaf_outlined,
            color: AppColors.rose,
            title: 'Энергия, не только срочность',
            body:
                'Учитывайте, сколько сил сейчас: низкая энергия — проще рутина и короткие шаги; '
                'высокая — можно взять чуть сложнее.',
          ),
          _TipCard(
            icon: Icons.calendar_today_outlined,
            color: AppColors.teal,
            title: 'Дедлайн как ориентир',
            body:
                'Срок помогает не забыть, но не наказывайте себя за сдвиг. Перенесите дату и отметьте один шаг на сегодня.',
          ),
          _TipCard(
            icon: Icons.celebration_outlined,
            color: AppColors.sand,
            title: 'Награда сразу после шага',
            body:
                'Мозгу с СДВГ нужна быстрая обратная связь. Закрыли шаг — короткая пауза, вода, '
                'галочка в приложении: это и есть геймификация.',
          ),
          const SizedBox(height: 24),
          Text(
            'Если тревога или выгорание мешают жить — обратитесь к специалисту.',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.ink),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      body,
                      style: TextStyle(
                        height: 1.45,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
