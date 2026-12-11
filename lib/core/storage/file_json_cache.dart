import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'json_cache.dart';

class FileJsonCache implements JsonCache {
  FileJsonCache([this._directory = getApplicationDocumentsDirectory]);

  final Future<Directory> Function() _directory;

  Future<File> _file(String name) async =>
      File('${(await _directory()).path}/$name.json');

  @override
  Future<Map<String, Object?>?> read(String name) async {
    try {
      final file = await _file(name);
      if (!await file.exists()) return null;
      final json = jsonDecode(await file.readAsString());
      return json is Map<String, Object?> ? json : null;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(String name, Map<String, Object?> data) async {
    try {
      final file = await _file(name);
      await file.writeAsString(jsonEncode(data));
    } on FileSystemException catch (error) {
      log('cache write failed: ${error.message}', name: 'cache');
    }
  }
}
