import 'package:flutter/material.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

/// Every layer owns its caps, including a partial or moving fill.
class KyronProgressBar extends StatelessWidget {
  const KyronProgressBar({
    super.key,
    this.value,
    this.minHeight = 4,
    this.backgroundColor,
    this.color,
  });

  final double? value;
  final double minHeight;
  final Color? backgroundColor;
  final Color? color;

  static const caps =
      BorderRadius.all(Radius.circular(RadiusTokens.radiusFull));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final share = value?.clamp(0.0, 1.0).toDouble();
    final fill = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: caps,
        color: color ?? scheme.primary,
      ),
    );
    return Semantics(
      value: share == null ? null : '${(share * 100).round()}%',
      child: SizedBox(
        height: minHeight,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: caps,
            color: backgroundColor ?? scheme.onSurface.withValues(alpha: .12),
          ),
          child: share == null
              ? _MovingFill(child: fill)
              : share == 0
                  ? null
                  : FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: share,
                      child: fill,
                    ),
        ),
      ),
    );
  }
}

class _MovingFill extends StatefulWidget {
  const _MovingFill({required this.child});
  final Widget child;

  @override
  State<_MovingFill> createState() => _MovingFillState();
}

class _MovingFillState extends State<_MovingFill>
    with SingleTickerProviderStateMixin {
  late final motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      motion.value = .5;
    } else if (!motion.isAnimating) {
      motion.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: motion,
        child: widget.child,
        builder: (context, child) => FractionallySizedBox(
          widthFactor: .34,
          alignment: AlignmentDirectional(
            Curves.easeInOut.transform(motion.value) * 2 - 1,
            0,
          ),
          child: child,
        ),
      );
}
