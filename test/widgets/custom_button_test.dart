import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_widgets_app/widgets/custom_button.dart';

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('CustomButton', () {
    testWidgets('показує текст', (tester) async {
      await tester.pumpWidget(wrap(CustomButton(text: 'Зберегти', onPressed: () {})));
      expect(find.text('Зберегти'), findsOneWidget);
    });

    testWidgets('викликає onPressed при тапі', (tester) async {
      var taps = 0;
      await tester.pumpWidget(wrap(CustomButton(text: 'Ок', onPressed: () => taps++)));
      await tester.tap(find.text('Ок'));
      expect(taps, 1);
    });

    testWidgets('у стані завантаження показує індикатор і не реагує', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
          wrap(CustomButton(text: 'Ок', isLoading: true, onPressed: () => taps++)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Ок'), findsNothing);
      await tester.tap(find.byType(FilledButton), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('outline-стиль малюється OutlinedButton', (tester) async {
      await tester.pumpWidget(wrap(
          CustomButton(text: 'x', style: CustomButtonStyle.outline, onPressed: () {})));
      expect(find.byType(OutlinedButton), findsOneWidget);
    });

    testWidgets('іконка відображається разом із текстом', (tester) async {
      await tester.pumpWidget(wrap(CustomButton(
        text: 'Надіслати',
        icon: const Icon(Icons.send),
        onPressed: () {},
      )));
      expect(find.byIcon(Icons.send), findsOneWidget);
      expect(find.text('Надіслати'), findsOneWidget);
    });

    testWidgets('без onPressed кнопка неактивна', (tester) async {
      await tester.pumpWidget(wrap(const CustomButton(text: 'Ні')));
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });
  });
}
