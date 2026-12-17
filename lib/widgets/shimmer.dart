import 'package:material_ui/material_ui.dart';

/// Мерехтлива заглушка на час завантаження. Градієнт їздить зліва направо.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) {
            final t = _controller.value;
            return LinearGradient(
              begin: Alignment(-1.5 + 3 * t, 0),
              end: Alignment(-0.5 + 3 * t, 0),
              colors: [
                scheme.surfaceContainerHighest,
                scheme.surfaceContainerLowest,
                scheme.surfaceContainerHighest,
              ],
            ).createShader(rect);
          },
          child: child,
        );
      },
    );
  }
}

/// Скелет картки товару, поки дані "вантажаться".
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final grey = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(color: grey, borderRadius: BorderRadius.circular(6)),
        );
    return Shimmer(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: grey, borderRadius: BorderRadius.circular(12)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [bar(140, 14), const SizedBox(height: 8), bar(90, 12), const SizedBox(height: 8), bar(60, 12)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
