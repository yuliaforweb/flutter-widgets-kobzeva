import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_widgets_app/main.dart';

void main() {
  testWidgets('додавання в кошик оновлює бейдж в AppBar', (tester) async {
    await tester.pumpWidget(const ShopApp());

    await tester.tap(find.text('Товари'));
    await tester.pump(const Duration(milliseconds: 1600)); // shimmer закінчився
    await tester.pump();

    await tester.tap(find.byKey(const Key('cart-p1')));
    await tester.pump();

    expect(find.byKey(const Key('cart-badge')), findsOneWidget);
  });

  testWidgets('обране з\'являється в профілі', (tester) async {
    await tester.pumpWidget(const ShopApp());
    await tester.tap(find.text('Товари'));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();

    await tester.tap(find.byKey(const Key('fav-p2')));
    await tester.pump();

    await tester.tap(find.text('Профіль'));
    await tester.pumpAndSettle();
    expect(find.text('Обране (1)'), findsOneWidget);
  });

  testWidgets('профіль: невалідний e-mail показує помилку', (tester) async {
    await tester.pumpWidget(const ShopApp());
    await tester.tap(find.text('Профіль'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined).last);
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'oops');
    await tester.tap(find.text('Зберегти'));
    await tester.pump();

    expect(find.textContaining('e-mail'), findsWidgets);
  });
}
