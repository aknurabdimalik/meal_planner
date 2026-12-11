String ageText(DateTime savedAt, DateTime now) {
  final minutes = now.difference(savedAt).inMinutes;
  if (minutes < 1) return 'только что';
  if (minutes < 60) return '$minutes мин назад';
  final hours = minutes ~/ 60;
  if (hours < 24) return '$hours ч назад';
  return '${hours ~/ 24} дн назад';
}
