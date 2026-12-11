import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/settings/settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('defaults before anything is chosen', () async {
    final settings = SettingsNotifier(await SharedPreferences.getInstance());
    expect(settings.darkMode, isFalse);
    expect(settings.defaultQuery, 'chicken');
    expect(settings.photoPath, isNull);
  });

  test('dark mode survives a restart', () async {
    final first = SettingsNotifier(await SharedPreferences.getInstance());
    await first.setDarkMode(true);
    final afterRestart = SettingsNotifier(
      await SharedPreferences.getInstance(),
    );
    expect(afterRestart.darkMode, isTrue);
  });
}
