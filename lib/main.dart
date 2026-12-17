import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'utils/app_state.dart';
import 'utils/constants.dart';
import 'utils/themes.dart';

void main() => runApp(const ShopApp());

class ShopApp extends StatefulWidget {
  const ShopApp({super.key});

  @override
  State<ShopApp> createState() => _ShopAppState();
}

class _ShopAppState extends State<ShopApp> {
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
