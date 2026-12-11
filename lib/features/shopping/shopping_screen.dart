import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/empty_view.dart';
import '../../core/ui/error_view.dart';
import '../../core/ui/loading_view.dart';
import '../plan/meal_plan.dart';
import '../plan/plan_notifier.dart';
import '../plan/plan_state.dart';
import 'shopping_item.dart';
import 'shopping_notifier.dart';
import 'shopping_state.dart';

class ShoppingScreen extends StatefulWidget {
  const ShoppingScreen({super.key});

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final plans = switch (context.read<PlanNotifier>().state) {
        PlanLoaded(:final plans) => plans,
        _ => const <MealPlan>[],
      };
      context.read<ShoppingNotifier>().load(plans);
    });
  }

  @override
  Widget build(BuildContext context) {
    final shopping = context.watch<ShoppingNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Список покупок')),
      body: switch (shopping.state) {
        ShoppingLoading() => const LoadingView(),
        ShoppingFailed(:final error) => ErrorView(
          error: error,
          onRetry: () => context.read<ShoppingNotifier>().retry(),
        ),
        ShoppingLoaded(:final items) when items.isEmpty => EmptyView(
          message: 'Покупать нечего: в плане нет неприготовленных блюд.',
          actionLabel: 'К плану',
          onAction: () => Navigator.pop(context),
        ),
        ShoppingLoaded(:final items) => _grid(shopping, items),
      },
    );
  }

  Widget _grid(ShoppingNotifier shopping, List<ShoppingItem> items) {
    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: constraints.maxWidth >= 600 ? 2 : 1,
          mainAxisExtent: 72,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return CheckboxListTile(
            value: shopping.isChecked(item.name),
            onChanged: (_) =>
                context.read<ShoppingNotifier>().toggle(item.name),
            title: Text(item.name),
            subtitle: Text(
              '${item.measureText} · ${item.meals.join(', ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
      ),
    );
  }
}
