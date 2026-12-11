import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/ui/age_text.dart';

void main() {
  test('age is shown in minutes, hours and days', () {
    final saved = DateTime(2026, 12, 11, 10);
    expect(ageText(saved, DateTime(2026, 12, 11, 10, 0, 30)), 'только что');
    expect(ageText(saved, DateTime(2026, 12, 11, 10, 15)), '15 мин назад');
    expect(ageText(saved, DateTime(2026, 12, 11, 12, 5)), '2 ч назад');
    expect(ageText(saved, DateTime(2026, 12, 13, 10)), '2 дн назад');
  });
}
