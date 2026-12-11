class ShoppingItem {
  const ShoppingItem({
    required this.name,
    required this.measures,
    required this.meals,
  });

  final String name;
  final List<String> measures;
  final Set<String> meals;

  String get measureText => measures.join(' + ');
}
