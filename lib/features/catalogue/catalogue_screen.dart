import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/ui/empty_view.dart';
import '../../core/ui/error_view.dart';
import '../../core/ui/loading_view.dart';
import '../../core/ui/stale_banner.dart';
import '../auth/auth_notifier.dart';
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
      appBar: AppBar(
        title: const Text('Рецепты'),
        actions: [
          IconButton(
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
            onPressed: () => _signOut(context),
          ),
        ],
      ),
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
            child: ListView.builder(
              itemCount: meals.length,
              itemBuilder: (context, index) => MealTile(meal: meals[index]),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthNotifier>().signOut();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
  }
}
