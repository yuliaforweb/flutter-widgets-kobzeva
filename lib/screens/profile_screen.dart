import 'package:material_ui/material_ui.dart';

import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/profile_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _editing = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _startEdit() {
    final user = AppScope.of(context).currentUser;
    _name.text = user?.name ?? '';
    _email.text = user?.email ?? '';
    setState(() {
      _editing = true;
      _error = null;
    });
  }

  void _save() {
    try {
      AppScope.of(context).updateUser(name: _name.text, email: _email.text);
      setState(() => _editing = false);
    } on ArgumentError catch (e) {
      setState(() => _error = e.message.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;

    return ListView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      children: [
        if (user != null) ProfileWidget(user: user, onEditPressed: _editing ? null : _startEdit),
        if (_editing) ...[
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Ім\'я', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'E-mail',
              border: const OutlineInputBorder(),
              errorText: _error,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Скасувати',
                  style: CustomButtonStyle.outline,
                  onPressed: () => setState(() => _editing = false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: CustomButton(text: 'Зберегти', onPressed: _save)),
            ],
          ),
        ],
        const SizedBox(height: 24),
        Text('Обране (${state.favoriteProducts.length})',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (state.favoriteProducts.isEmpty)
          const Text('Поки порожньо. Свайпни товар або тапни сердечко.')
        else
          for (final p in state.favoriteProducts)
            ListTile(
              leading: Text(p.emoji, style: const TextStyle(fontSize: 26)),
              title: Text(p.title),
              trailing: Text('${p.price.toStringAsFixed(0)} грн'),
            ),
      ],
    );
  }
}
