import '../models/product.dart';
import '../models/user.dart';

abstract final class AppConstants {
  static const appTitle = 'Мої віджети';
  static const maxCartItems = 20;
  static const defaultPadding = 16.0;

  /// Фейкова "відповідь API", поки справжнього сервера немає.
  static const demoUser = User(
    id: 'u1',
    name: 'Юлія Кобзева',
    email: 'yulia@example.com',
  );

  static const products = <Product>[
    Product(id: 'p1', title: 'Кавова чашка', description: 'Кераміка, 300 мл', price: 220, emoji: '☕'),
    Product(id: 'p2', title: 'Блокнот', description: 'А5, у клітинку, 80 аркушів', price: 95, emoji: '📓'),
    Product(id: 'p3', title: 'Навушники', description: 'Накладні, провідні', price: 640, emoji: '🎧'),
    Product(id: 'p4', title: 'Рослина в горщику', description: 'Фікус, 30 см', price: 350, emoji: '🪴'),
    Product(id: 'p5', title: 'Рюкзак', description: 'Під ноутбук 15"', price: 1290, emoji: '🎒'),
    Product(id: 'p6', title: 'Лампа', description: 'Настільна, тепле світло', price: 480, emoji: '💡'),
  ];
}
