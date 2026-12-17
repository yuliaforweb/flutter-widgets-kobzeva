import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/product_card.dart';
import '../widgets/shimmer.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late Future<List<Product>> _future = _load();

  /// Імітація запиту: пів-дві секунди чекаємо, поки показується shimmer.
  Future<List<Product>> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    return AppConstants.products;
  }

  Future<void> _reload() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return FutureBuilder<List<Product>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return ListView(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            children: List.generate(5, (_) => const ProductCardSkeleton()),
          );
        }
        final products = snapshot.data ?? const [];
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView.builder(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];
              return ProductCard(
                product: p,
                isFavorite: state.isFavorite(p),
                onFavoriteToggle: () => state.toggleFavorite(p),
                onAddToCart: () {
                  final ok = state.addToCart(p);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Text(ok ? '«${p.title}» у кошику' : 'Кошик повний'),
                      duration: const Duration(seconds: 1),
                    ));
                },
              );
            },
          ),
        );
      },
    );
  }
}
