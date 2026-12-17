import 'package:material_ui/material_ui.dart';

import '../models/product.dart';

/// Картка товару. Тап по зображенню збільшує його, свайп вліво/вправо
/// додає в обране або прибирає, кнопки "стискаються" при натисканні.
class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.onAddToCart,
  });

  final Product product;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onAddToCart;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _zoomed = false;
  bool _cartPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = widget.product;

    return Dismissible(
      key: ValueKey('dismiss-${p.id}'),
      // не прибираємо картку зі списку: свайп лише перемикає обране
      confirmDismiss: (_) async {
        widget.onFavoriteToggle?.call();
        return false;
      },
      background: _swipeBackground(scheme, Alignment.centerLeft),
      secondaryBackground: _swipeBackground(scheme, Alignment.centerRight),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              GestureDetector(
                key: Key('image-${p.id}'),
                onTap: () => setState(() => _zoomed = !_zoomed),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: AnimatedScale(
                    scale: _zoomed ? 1.25 : 1,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(child: Text(p.emoji, style: const TextStyle(fontSize: 34))),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.title, style: theme.textTheme.titleMedium),
                    Text(
                      p.description,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Text('${p.price.toStringAsFixed(0)} грн', style: theme.textTheme.titleSmall),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    key: Key('fav-${p.id}'),
                    onPressed: widget.onFavoriteToggle,
                    tooltip: widget.isFavorite ? 'Прибрати з обраного' : 'В обране',
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                      child: Icon(
                        widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(widget.isFavorite),
                        color: widget.isFavorite ? scheme.error : null,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTapDown: (_) => setState(() => _cartPressed = true),
                    onTapCancel: () => setState(() => _cartPressed = false),
                    onTapUp: (_) => setState(() => _cartPressed = false),
                    onTap: widget.onAddToCart,
                    child: AnimatedScale(
                      scale: _cartPressed ? 0.8 : 1,
                      duration: const Duration(milliseconds: 100),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(Icons.add_shopping_cart,
                            key: Key('cart-${p.id}'), color: scheme.primary),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _swipeBackground(ColorScheme scheme, Alignment alignment) => Container(
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.favorite, color: scheme.onErrorContainer),
      );
}
