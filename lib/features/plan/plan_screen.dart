import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/empty_view.dart';
import '../../core/ui/error_view.dart';
import '../../core/ui/loading_view.dart';
import 'plan_notifier.dart';
import 'plan_state.dart';
import 'plan_tile.dart';
import '../../core/routes.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.onOpenCatalogue});

  final VoidCallback onOpenCatalogue;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlanNotifier>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мой план'),
        actions: [
          IconButton(
            tooltip: 'Список покупок',
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.pushNamed(context, Routes.shopping),
          ),
        ],
      ),
      body: switch (state) {
        PlanLoading() => const LoadingView(),
        PlanFailed(:final error) => ErrorView(
          error: error,
          onRetry: () => context.read<PlanNotifier>().load(),
        ),
        PlanLoaded(:final plans) when plans.isEmpty => EmptyView(
          message: 'План пока пуст. Найдите рецепт и добавьте его.',
          actionLabel: 'К рецептам',
          onAction: onOpenCatalogue,
        ),
        PlanLoaded(:final plans) => RefreshIndicator(
          onRefresh: () => context.read<PlanNotifier>().load(),
          child: ListView.builder(
            itemCount: plans.length,
            itemBuilder: (context, index) => PlanTile(plan: plans[index]),
          ),
        ),
      },
    );
  }
}
