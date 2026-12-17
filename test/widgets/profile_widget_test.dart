import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_widgets_app/models/user.dart';
import 'package:mobile_widgets_app/widgets/profile_widget.dart';

const user = User(id: '1', name: 'Юлія Кобзева', email: 'y@example.com');

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('показує ім\'я, пошту й ініціали', (tester) async {
    await tester.pumpWidget(wrap(const ProfileWidget(user: user)));
    expect(find.text('Юлія Кобзева'), findsOneWidget);
    expect(find.text('y@example.com'), findsOneWidget);
    expect(find.text('ЮК'), findsOneWidget);
  });

  testWidgets('кнопка редагування викликає колбек', (tester) async {
    var edited = false;
    await tester.pumpWidget(wrap(ProfileWidget(user: user, onEditPressed: () => edited = true)));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    expect(edited, isTrue);
  });

  testWidgets('без колбека кнопки редагування немає', (tester) async {
    await tester.pumpWidget(wrap(const ProfileWidget(user: user)));
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
  });

  testWidgets('компактний режим працює на вузькому екрані', (tester) async {
    tester.view.physicalSize = const Size(300, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(const ProfileWidget(user: user, isCompact: true)));
    expect(tester.takeException(), isNull);
  });
}
