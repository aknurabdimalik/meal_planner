import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'meal.dart';

class MealTile extends StatelessWidget {
  const MealTile({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final thumb = meal.thumb;
    final details = [meal.category, meal.area].whereType<String>().join(' · ');
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: thumb == null
            ? const Icon(Icons.restaurant, size: 56)
            : Image.network(
                thumb,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.restaurant, size: 56),
              ),
      ),
      title: Text(meal.name),
      subtitle: details.isEmpty ? null : Text(details),
      onTap: () =>
          Navigator.pushNamed(context, Routes.mealDetail, arguments: meal),
    );
  }
}
