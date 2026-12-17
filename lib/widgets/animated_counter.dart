import 'package:material_ui/material_ui.dart';

/// Лічильник з анімаціями: число "підстрибує" при зміні, колір плавно
/// переходить у "максимум", а смужка прогресу доїжджає до нового значення.
class AnimatedCounter extends StatefulWidget {
  const AnimatedCounter({
    super.key,
    this.initialValue = 0,
    this.maxValue = 100,
    this.animationDuration = const Duration(milliseconds: 300),
    this.primaryColor,
  });

  final int initialValue;
  final int maxValue;
  final Duration animationDuration;
  final Color? primaryColor;

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter> with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _colorController;
  late Animation<double> _scale;
  late int _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue.clamp(0, widget.maxValue);
    _scaleController = AnimationController(vsync: this, duration: widget.animationDuration);
    // 1 -> 1.35 -> 1: туди й назад
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0).chain(CurveTween(curve: Curves.bounceOut)), weight: 60),
    ]).animate(_scaleController);
    _colorController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
      value: _value >= widget.maxValue ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(AnimatedCounter old) {
    super.didUpdateWidget(old);
    if (old.animationDuration != widget.animationDuration) {
      _scaleController.duration = widget.animationDuration;
      _colorController.duration = widget.animationDuration;
    }
    if (_value > widget.maxValue) {
      setState(() => _value = widget.maxValue);
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  void _change(int delta) {
    final next = (_value + delta).clamp(0, widget.maxValue);
    if (next == _value) return;
    setState(() => _value = next);
    _scaleController.forward(from: 0);
    if (next >= widget.maxValue) {
      _colorController.forward();
    } else {
      _colorController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = widget.primaryColor ?? scheme.primary;
    final colorTween = ColorTween(begin: base, end: scheme.tertiary);

    return AnimatedBuilder(
      animation: _colorController,
      builder: (context, _) {
        final color = colorTween.evaluate(_colorController)!;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: _scale,
                  child: Text(
                    '$_value',
                    key: const Key('counter-value'),
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: _value / widget.maxValue),
                  duration: widget.animationDuration * 2,
                  curve: Curves.easeInOut,
                  builder: (context, progress, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: progress, minHeight: 10, color: color),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _value >= widget.maxValue ? 'Максимум!' : '$_value з ${widget.maxValue}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _BounceButton(
                      key: const Key('minus'),
                      icon: Icons.remove,
                      onTap: () => _change(-1),
                    ),
                    const SizedBox(width: 24),
                    _BounceButton(
                      key: const Key('plus'),
                      icon: Icons.add,
                      onTap: () => _change(1),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Кругла кнопка, яка стискається під пальцем і відскакує.
class _BounceButton extends StatefulWidget {
  const _BounceButton({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_BounceButton> createState() => _BounceButtonState();
}

class _BounceButtonState extends State<_BounceButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.85 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: CircleAvatar(
          radius: 24,
          backgroundColor: scheme.primaryContainer,
          child: Icon(widget.icon, color: scheme.onPrimaryContainer),
        ),
      ),
    );
  }
}
