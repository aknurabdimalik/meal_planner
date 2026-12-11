import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(
    this._prefs, [
    this._documents = getApplicationDocumentsDirectory,
  ]);

  final SharedPreferences _prefs;
  final Future<Directory> Function() _documents;

  static const _darkKey = 'dark_mode';
  static const _queryKey = 'default_query';
  static const _photoKey = 'photo_path';

  bool get darkMode => _prefs.getBool(_darkKey) ?? false;
  String get defaultQuery => _prefs.getString(_queryKey) ?? 'chicken';
  String? get photoPath => _prefs.getString(_photoKey);

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_darkKey, value);
    notifyListeners();
  }

  Future<void> setDefaultQuery(String value) async {
    await _prefs.setString(_queryKey, value);
    notifyListeners();
  }

  Future<bool> savePhoto(String tempPath) async {
    try {
      final dir = await _documents();
      final name = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final saved = await File(tempPath).copy('${dir.path}/$name');
      final old = photoPath;
      await _prefs.setString(_photoKey, saved.path);
      notifyListeners();
      if (old != null) await File(old).delete();
      return true;
    } on FileSystemException catch (error) {
      log('photo save failed: ${error.message}', name: 'settings');
      return false;
    }
  }
}
