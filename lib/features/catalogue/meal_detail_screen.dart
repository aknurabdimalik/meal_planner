import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes.dart';
import '../../core/ui/short_date.dart';
import '../plan/meal_plan.dart';
import '../plan/meal_type.dart';

import 'meal.dart';

class MealDetailScreen extends StatelessWidget {
  const MealDetailScreen({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final thumb = meal.thumb;
    final source = meal.source;
    final instructions = meal.instructions;
    return Scaffold(
      appBar: AppBar(title: Text(meal.name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addToPlan(context),
        icon: const Icon(Icons.playlist_add),
        label: const Text('В план'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (thumb != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(thumb, height: 220, fit: BoxFit.cover),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final tag in [meal.category, meal.area].whereType<String>())
                Chip(label: Text(tag)),
            ],
          ),
          const SizedBox(height: 16),
          Text('Ингредиенты', style: Theme.of(context).textTheme.titleMedium),
          for (final item in meal.ingredients)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(item.name),
              trailing: Text(item.measure),
            ),
          if (instructions != null) ...[
            const SizedBox(height: 16),
            Text(
              'Как готовить',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(instructions.replaceAll('\r', '')),
          ],
          if (source != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _open(context, source),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Открыть источник'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, String link) async {
    final uri = Uri.tryParse(link);
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть ссылку')),
      );
    }
  }

  Future<void> _addToPlan(BuildContext context) async {
    final now = DateTime.now();
    final draft = MealPlan(
      id: '',
      mealId: meal.id,
      mealName: meal.name,
      mealThumb: meal.thumb ?? '',
      date: DateTime.utc(now.year, now.month, now.day),
      mealType: MealType.dinner,
      servings: 2,
      done: false,
      notes: '',
    );
    final saved = await Navigator.pushNamed<MealPlan>(
      context,
      Routes.planForm,
      arguments: draft,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Добавлено в план на ${shortDate(saved.date)}')),
    );
  }
}
