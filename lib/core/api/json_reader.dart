T readField<T>(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('$key: expected $T, got ${value.runtimeType}');
}
