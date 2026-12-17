import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../models/user.dart';
import 'constants.dart';

/// Єдине джерело правди для обраного, кошика і користувача.
/// Списки не змінюємо на місці, а підміняємо новими - так простіше відстежувати зміни.
class AppState extends ChangeNotifier {
  AppState({User? user}) : _currentUser = user;

  List<Product> _favoriteProducts = const [];
  User? _currentUser;
  int _cartItemsCount = 0;

  List<Product> get favoriteProducts => _favoriteProducts;
  User? get currentUser => _currentUser;
  int get cartItemsCount => _cartItemsCount;

  bool isFavorite(Product p) => _favoriteProducts.contains(p);

  void toggleFavorite(Product product) {
    if (isFavorite(product)) {
      _favoriteProducts = [
        for (final p in _favoriteProducts)
          if (p != product) p,
      ];
    } else {
      _favoriteProducts = [..._favoriteProducts, product];
    }
    notifyListeners();
  }

  /// Повертає false, якщо кошик уже повний.
  bool addToCart(Product product) {
    if (_cartItemsCount >= AppConstants.maxCartItems) return false;
    _cartItemsCount++;
    notifyListeners();
    return true;
  }

  void clearCart() {
    if (_cartItemsCount == 0) return;
    _cartItemsCount = 0;
    notifyListeners();
  }

  void updateUser({required String name, required String email}) {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('Ім\'я не може бути порожнім');
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(cleanEmail)) {
      throw ArgumentError('Схоже, e-mail написаний із помилкою');
    }
    final user = _currentUser;
    _currentUser = user == null
        ? User(id: 'new', name: cleanName, email: cleanEmail)
        : user.copyWith(name: cleanName, email: cleanEmail);
    notifyListeners();
  }
}

/// Дає доступ до AppState з будь-якого місця дерева: AppScope.of(context).
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не знайдено вище по дереву');
    return scope!.notifier!;
  }
}
