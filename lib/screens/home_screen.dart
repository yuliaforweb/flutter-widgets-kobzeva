import 'package:material_ui/material_ui.dart';

import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/animated_counter.dart';
import '../widgets/custom_button.dart';
import '../widgets/profile_widget.dart';
import 'products_screen.dart';
import 'profile_screen.dart';

/// Каркас із нижньою навігацією. Перша вкладка - демо-вітрина віджетів.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.appTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Badge(
              isLabelVisible: state.cartItemsCount > 0,
              label: Text('${state.cartItemsCount}', key: const Key('cart-badge')),
              child: IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                tooltip: 'Очистити кошик',
                onPressed: state.clearCart,
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: const [ShowcaseTab(), ProductsScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.widgets_outlined), label: 'Віджети'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Товари'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Профіль'),
        ],
      ),
    );
  }
}

/// Усі кастомні віджети на одному екрані з перемикачами параметрів.
class ShowcaseTab extends StatefulWidget {
  const ShowcaseTab({super.key});

  @override
  State<ShowcaseTab> createState() => _ShowcaseTabState();
}

class _ShowcaseTabState extends State<ShowcaseTab> {
  bool _compact = false;
  bool _loading = false;
  bool _disabled = false;
  CustomButtonStyle _style = CustomButtonStyle.primary;
  double _max = 10;

  Future<void> _fakeLoad() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      children: [
        Text('ProfileWidget', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        if (state.currentUser != null)
          ProfileWidget(user: state.currentUser!, isCompact: _compact, onEditPressed: () {}),
        SwitchListTile(
          title: const Text('Компактний режим'),
          value: _compact,
          onChanged: (v) => setState(() => _compact = v),
        ),
        const Divider(height: 32),
        Text('CustomButton', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        SegmentedButton<CustomButtonStyle>(
          showSelectedIcon: false,
          segments: [
            for (final s in CustomButtonStyle.values)
              ButtonSegment(value: s, label: Text(s.name)),
          ],
          selected: {_style},
          onSelectionChanged: (s) => setState(() => _style = s.first),
        ),
        const SizedBox(height: 12),
        CustomButton(
          text: 'Приклад кнопки',
          style: _style,
          icon: const Icon(Icons.send, size: 18),
          isLoading: _loading,
          onPressed: _disabled ? null : _fakeLoad,
        ),
        SwitchListTile(
          title: const Text('Вимкнена'),
          value: _disabled,
          onChanged: (v) => setState(() => _disabled = v),
        ),
        const Divider(height: 32),
        Text('AnimatedCounter', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        // key змінюється разом з максимумом - лічильник стартує заново
        AnimatedCounter(key: ValueKey(_max), maxValue: _max.round()),
        Slider(
          value: _max,
          min: 3,
          max: 20,
          divisions: 17,
          label: 'максимум ${_max.round()}',
          onChanged: (v) => setState(() => _max = v),
        ),
      ],
    );
  }
}
