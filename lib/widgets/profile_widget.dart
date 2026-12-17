import 'package:material_ui/material_ui.dart';

import '../models/user.dart';

/// Профіль користувача у двох режимах: компактний (рядок) і розгорнутий (картка).
/// У розгорнутому режимі на вузькому екрані (<360) аватар менший.
class ProfileWidget extends StatelessWidget {
  const ProfileWidget({
    super.key,
    required this.user,
    this.onEditPressed,
    this.isCompact = false,
  });

  final User user;
  final VoidCallback? onEditPressed;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: LayoutBuilder(
        builder: (context, box) {
          final narrow = box.maxWidth < 360;
          final radius = isCompact ? 22.0 : (narrow ? 32.0 : 44.0);

          final avatar = CircleAvatar(
            radius: radius,
            backgroundColor: scheme.primaryContainer,
            child: Text(
              user.initials,
              style: TextStyle(
                fontSize: radius * 0.7,
                fontWeight: FontWeight.w600,
                color: scheme.onPrimaryContainer,
              ),
            ),
          );

          final texts = Column(
            crossAxisAlignment: isCompact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(user.name, style: isCompact ? theme.textTheme.titleMedium : theme.textTheme.headlineSmall),
              const SizedBox(height: 2),
              Text(
                user.email,
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          );

          final editButton = onEditPressed == null
              ? null
              : IconButton(
                  onPressed: onEditPressed,
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Редагувати',
                );

          if (isCompact) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  avatar,
                  const SizedBox(width: 12),
                  Expanded(child: texts),
                  if (editButton != null) editButton,
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                avatar,
                const SizedBox(height: 12),
                texts,
                if (editButton != null) ...[const SizedBox(height: 8), editButton],
              ],
            ),
          );
        },
      ),
    );
  }
}
