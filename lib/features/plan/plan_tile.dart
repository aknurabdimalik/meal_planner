import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/error_view.dart';
import '../../core/ui/short_date.dart';
import 'meal_plan.dart';
import 'plan_notifier.dart';

import '../../core/routes.dart';

class PlanTile extends StatelessWidget {
  const PlanTile({super.key, required this.plan});

  final MealPlan plan;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(value: plan.done, onChanged: (_) => _toggle(context)),
      title: Text(
        plan.mealName,
        style: plan.done
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(
        '${plan.mealType.label} · ${shortDate(plan.date)} · ${plan.servings} порц.',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) =>
            value == 'edit' ? _edit(context) : _confirmDelete(context),
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Изменить')),
          PopupMenuItem(value: 'delete', child: Text('Удалить')),
        ],
      ),
    );
  }

  Future<void> _toggle(BuildContext context) async {
    final error = await context.read<PlanNotifier>().toggleDone(plan);
    if (error != null && context.mounted) _showError(context, error);
  }

  Future<void> _edit(BuildContext context) async {
    final saved = await Navigator.pushNamed<MealPlan>(
      context,
      Routes.planForm,
      arguments: plan,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Сохранено')));
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить из плана?'),
        content: Text(plan.mealName),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final error = await context.read<PlanNotifier>().delete(plan.id);
    if (error != null && context.mounted) _showError(context, error);
  }

  void _showError(BuildContext context, ApiException error) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(errorText(error))));
  }
}
