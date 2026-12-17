import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_widgets_app/widgets/animated_counter.dart';

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

Future<void> tapKey(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('стартове значення', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter(initialValue: 4, maxValue: 10)));
    expect(find.text('4'), findsOneWidget);
    expect(find.text('4 з 10'), findsOneWidget);
  });

  testWidgets('плюс і мінус міняють значення', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter(maxValue: 10)));
    await tapKey(tester, 'plus');
    await tapKey(tester, 'plus');
    expect(find.text('2'), findsOneWidget);
    await tapKey(tester, 'minus');
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('нижче нуля не йде', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter(maxValue: 5)));
    await tapKey(tester, 'minus');
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('на максимумі з\'являється підпис і далі не росте', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter(initialValue: 2, maxValue: 3)));
    await tapKey(tester, 'plus');
    expect(find.text('Максимум!'), findsOneWidget);
    await tapKey(tester, 'plus');
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('після зняття з екрана контролери звільняються без помилок', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter()));
    await tapKey(tester, 'plus');
    await tester.pumpWidget(wrap(const SizedBox()));
    expect(tester.takeException(), isNull);
  });
}
