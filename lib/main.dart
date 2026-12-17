import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'utils/app_state.dart';
import 'utils/constants.dart';
import 'utils/themes.dart';

void main() => runApp(const WidgetsApp());

class WidgetsApp extends StatefulWidget {
  const WidgetsApp({super.key});

  @override
  State<WidgetsApp> createState() => _WidgetsAppState();
}

class _WidgetsAppState extends State<WidgetsApp> {
  // стан живе у State, щоб не губитись при перебудові MaterialApp
  final _state = AppState(user: AppConstants.demoUser);

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: AppConstants.appTitle,
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: const HomeScreen(),
      ),
    );
  }
}
