class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.emoji,
  });

  final String id;
  final String title;
  final String description;
  final double price;

  /// Замість картинок з мережі - емодзі, щоб застосунок працював офлайн.
  final String emoji;

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
