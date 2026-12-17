import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_widgets_app/models/product.dart';
import 'package:mobile_widgets_app/widgets/product_card.dart';

const product = Product(id: 'p1', title: 'Чашка', description: 'Кераміка', price: 220, emoji: '☕');

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('показує назву, опис і ціну', (tester) async {
    await tester.pumpWidget(wrap(const ProductCard(product: product)));
    expect(find.text('Чашка'), findsOneWidget);
    expect(find.text('Кераміка'), findsOneWidget);
    expect(find.text('220 грн'), findsOneWidget);
  });

  testWidgets('сердечко викликає onFavoriteToggle', (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(ProductCard(product: product, onFavoriteToggle: () => n++)));
    await tester.tap(find.byKey(const Key('fav-p1')));
    expect(n, 1);
  });

  testWidgets('кошик викликає onAddToCart', (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(ProductCard(product: product, onAddToCart: () => n++)));
    await tester.tap(find.byKey(const Key('cart-p1')));
    expect(n, 1);
  });

  testWidgets('свайп перемикає обране, а картка лишається', (tester) async {
    var n = 0;
    await tester.pumpWidget(wrap(ProductCard(product: product, onFavoriteToggle: () => n++)));
    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(n, 1);
    expect(find.text('Чашка'), findsOneWidget);
  });

  testWidgets('іконка обраного залежить від isFavorite', (tester) async {
    await tester.pumpWidget(wrap(const ProductCard(product: product, isFavorite: true)));
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    await tester.pumpWidget(wrap(const ProductCard(product: product)));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('тап по зображенню не ламає віджет (зум)', (tester) async {
    await tester.pumpWidget(wrap(const ProductCard(product: product)));
    await tester.tap(find.byKey(const Key('image-p1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
