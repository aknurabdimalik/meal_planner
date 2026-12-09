import '../../core/api/json_reader.dart';
import 'meal_type.dart';

class MealPlan {
  const MealPlan({
    required this.id,
    required this.mealId,
    required this.mealName,
    required this.mealThumb,
    required this.date,
    required this.mealType,
    required this.servings,
    required this.done,
    required this.notes,
  });

  factory MealPlan.fromJson(Map<String, Object?> json) {
    return MealPlan(
      id: readField<String>(json, 'id'),
      mealId: readField<String>(json, 'mealId'),
      mealName: readField<String>(json, 'mealName'),
      mealThumb: readField<String>(json, 'mealThumb'),
      date: DateTime.parse(readField<String>(json, 'date')),
      mealType: MealType.fromJson(readField<String>(json, 'mealType')),
      servings: readField<num>(json, 'servings').toInt(),
      done: readField<bool>(json, 'done'),
      notes: readField<String>(json, 'notes'),
    );
  }

  final String id;
  final String mealId;
  final String mealName;
  final String mealThumb;
  final DateTime date;
  final MealType mealType;
  final int servings;
  final bool done;
  final String notes;

  bool isMissed(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    final planned = DateTime(date.year, date.month, date.day);
    return !done && planned.isBefore(day);
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'mealId': mealId,
    'mealName': mealName,
    'mealThumb': mealThumb,
    'date': date.toIso8601String(),
    'mealType': mealType.name,
    'servings': servings,
    'done': done,
    'notes': notes,
  };

  MealPlan copyWith({
    String? id,
    String? mealId,
    String? mealName,
    String? mealThumb,
    DateTime? date,
    MealType? mealType,
    int? servings,
    bool? done,
    String? notes,
  }) => MealPlan(
    id: id ?? this.id,
    mealId: mealId ?? this.mealId,
    mealName: mealName ?? this.mealName,
    mealThumb: mealThumb ?? this.mealThumb,
    date: date ?? this.date,
    mealType: mealType ?? this.mealType,
    servings: servings ?? this.servings,
    done: done ?? this.done,
    notes: notes ?? this.notes,
  );
}
