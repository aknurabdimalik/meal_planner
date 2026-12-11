abstract interface class JsonCache {
  Future<Map<String, Object?>?> read(String name);
  Future<void> write(String name, Map<String, Object?> data);
}
