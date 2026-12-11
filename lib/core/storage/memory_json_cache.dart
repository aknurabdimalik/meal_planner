import 'json_cache.dart';

class MemoryJsonCache implements JsonCache {
  final Map<String, Map<String, Object?>> _data = {};

  @override
  Future<Map<String, Object?>?> read(String name) async => _data[name];

  @override
  Future<void> write(String name, Map<String, Object?> data) async =>
      _data[name] = data;
}
