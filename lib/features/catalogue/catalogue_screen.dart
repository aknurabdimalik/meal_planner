import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/empty_view.dart';
import '../../core/ui/error_view.dart';
import '../../core/ui/loading_view.dart';
import '../../core/ui/stale_banner.dart';
import 'catalogue_notifier.dart';
import 'catalogue_state.dart';
import 'meal.dart';
import 'meal_tile.dart';

class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogueNotifier>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Рецепты')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Поиск рецепта',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (text) =>
                  context.read<CatalogueNotifier>().searchAsYouType(text),
              onSubmitted: (text) =>
                  context.read<CatalogueNotifier>().search(text),
            ),
          ),
          Expanded(
            child: switch (state) {
              CatalogueLoading() => const LoadingView(),
              CatalogueFailed(:final error) => ErrorView(
                error: error,
                onRetry: () => context.read<CatalogueNotifier>().retry(),
              ),
              CatalogueLoaded(:final meals) when meals.isEmpty =>
                const EmptyView(
                  message: 'Ничего не найдено. Попробуйте другое название.',
                ),
              CatalogueLoaded(:final meals, :final cachedAt) => _list(
                context,
                meals,
                cachedAt,
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, List<Meal> meals, DateTime? cachedAt) {
    return Column(
      children: [
        if (cachedAt != null) StaleBanner(savedAt: cachedAt),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<CatalogueNotifier>().retry(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 600) {
                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 320,
                          childAspectRatio: 3,
                        ),
                    itemCount: meals.length,
                    itemBuilder: (context, index) =>
                        MealTile(meal: meals[index]),
                  );
                }
                return ListView.builder(
                  itemCount: meals.length,
                  itemBuilder: (context, index) => MealTile(meal: meals[index]),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
