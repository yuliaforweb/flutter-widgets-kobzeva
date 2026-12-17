import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/models/product.dart';
import 'package:mobile_widgets_app/models/user.dart';
import 'package:mobile_widgets_app/utils/app_state.dart';
import 'package:mobile_widgets_app/utils/constants.dart';

const a = Product(id: 'a', title: 'A', description: '', price: 1, emoji: 'a');
const b = Product(id: 'b', title: 'B', description: '', price: 2, emoji: 'b');

void main() {
  late AppState state;
  late int notified;

  setUp(() {
    state = AppState(user: const User(id: '1', name: 'Юля', email: 'y@x.ua'));
    notified = 0;
    state.addListener(() => notified++);
  });

  test('обране перемикається і сповіщає слухачів', () {
    state.toggleFavorite(a);
    expect(state.isFavorite(a), isTrue);
    state.toggleFavorite(a);
    expect(state.isFavorite(a), isFalse);
    expect(notified, 2);
  });

  test('список обраного підміняється, а не змінюється на місці', () {
    final before = state.favoriteProducts;
    state.toggleFavorite(a);
    state.toggleFavorite(b);
    expect(before, isEmpty);
    expect(state.favoriteProducts, [a, b]);
  });

  test('кошик рахує і має межу', () {
    for (var i = 0; i < AppConstants.maxCartItems; i++) {
      expect(state.addToCart(a), isTrue);
    }
    expect(state.addToCart(a), isFalse);
    expect(state.cartItemsCount, AppConstants.maxCartItems);
  });

  test('clearCart на порожньому кошику не сповіщає', () {
    state.clearCart();
    expect(notified, 0);
    state.addToCart(a);
    state.clearCart();
    expect(state.cartItemsCount, 0);
  });

  test('updateUser оновлює дані', () {
    state.updateUser(name: '  Юлія ', email: 'new@mail.ua');
    expect(state.currentUser!.name, 'Юлія');
    expect(state.currentUser!.email, 'new@mail.ua');
  });

  test('updateUser відхиляє порожнє ім\'я і криву пошту', () {
    expect(() => state.updateUser(name: ' ', email: 'a@b.ua'), throwsArgumentError);
    expect(() => state.updateUser(name: 'Ю', email: 'не пошта'), throwsArgumentError);
    expect(state.currentUser!.name, 'Юля');
  });

  test('ініціали користувача', () {
    expect(const User(id: '1', name: 'юлія кобзева', email: '').initials, 'ЮК');
    expect(const User(id: '1', name: 'Мадонна', email: '').initials, 'М');
  });
}
