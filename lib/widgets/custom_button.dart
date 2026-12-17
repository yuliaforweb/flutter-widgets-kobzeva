import 'package:material_ui/material_ui.dart';

enum CustomButtonStyle { primary, secondary, danger, outline }

/// Кнопка з чотирма стилями, іконкою і станом завантаження.
/// Приклад: CustomButton(text: 'Зберегти', style: CustomButtonStyle.primary, onPressed: save)
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = CustomButtonStyle.primary,
    this.icon,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final CustomButtonStyle style;
  final Widget? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final (Color bg, Color fg) = switch (style) {
      CustomButtonStyle.primary => (scheme.primary, scheme.onPrimary),
      CustomButtonStyle.secondary => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      CustomButtonStyle.danger => (scheme.error, scheme.onError),
      CustomButtonStyle.outline => (Colors.transparent, scheme.primary),
    };

    // під час завантаження натискання вимкнені
    final VoidCallback? handler = isLoading ? null : onPressed;

    final label = isLoading
        ? SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: 8)],
              Text(text),
            ],
          );

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

    if (style == CustomButtonStyle.outline) {
      return OutlinedButton(
        onPressed: handler,
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          shape: shape,
          side: BorderSide(color: handler == null ? scheme.outlineVariant : scheme.primary),
        ),
        child: label,
      );
    }

    return FilledButton(
      onPressed: handler,
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
        shape: shape,
      ),
      child: label,
    );
  }
}
