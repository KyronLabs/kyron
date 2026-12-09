import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

class KyronToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String semanticsLabel;

  /// False for a setting the server has not answered for yet: taps do
  /// nothing and the whole control sits at half its strength, the way a
  /// disabled Material switch does.
  final bool enabled;

  const KyronToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticsLabel,
    this.enabled = true,
  });

  @override
  State<KyronToggle> createState() => _KyronToggleState();
}

class _KyronToggleState extends State<KyronToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: MotionTokens.micro,
      value: widget.value ? 1.0 : 0.0,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 20.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(KyronToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      widget.value ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: widget.semanticsLabel,
      value: widget.value ? 'On' : 'Off',
      toggled: widget.value,
      child: GestureDetector(
        onTap: widget.enabled
            ? () {
                // The tick is the switch's click: it lands as the knob
                // starts moving, not when the server agrees.
                HapticFeedback.selectionClick();
                widget.onChanged(!widget.value);
              }
            : null,
        child: Opacity(
          opacity: widget.enabled ? 1.0 : 0.5,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Container(
                width: 48,
                height: 28,
                decoration: BoxDecoration(
                  // On is Kyron's accent, the colour every other primary
                  // control in the design system carries. The violet-to-teal
                  // gradient this replaced was the only place in the app a
                  // control lit up in colours the design system does not have.
                  color: widget.value
                      ? scheme.primary
                      : (isDark
                          ? const Color(0xFF333333)
                          : const Color(0xFFD1D5DB)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Stack(
                    children: [
                      Positioned(
                        left: _animation.value,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A setting row whose switch is a [KyronToggle].
///
/// The same shape as a `SwitchListTile` -- a leading icon, a title, a detail
/// line, and the switch at the end -- so a screen can swap one for the other
/// without reflowing. Material's own switch is what this replaces: the row
/// with the "Data Saver" switch on the settings screen is the shape every
/// setting row now follows.
class KyronSwitchTile extends StatelessWidget {
  final Key? tileKey;
  final bool value;

  /// Null greys the toggle out, the way a `SwitchListTile.onChanged: null`
  /// does: not until the server has said what the setting is.
  final ValueChanged<bool>? onChanged;
  final String title;
  final String? subtitle;
  final Widget? secondary;
  final String semanticsLabel;

  const KyronSwitchTile({
    super.key,
    this.tileKey,
    required this.value,
    required this.onChanged,
    required this.title,
    required this.semanticsLabel,
    this.subtitle,
    this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    // The whole row toggles, the way a SwitchListTile does: a switch at the
    // end of a wide phone screen is a reach.
    return ListTile(
      key: tileKey,
      contentPadding: EdgeInsets.zero,
      leading: secondary,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      onTap: onChanged == null ? null : () => onChanged!(!value),
      trailing: KyronToggle(
        value: value,
        onChanged: onChanged ?? (_) {},
        enabled: onChanged != null,
        semanticsLabel: semanticsLabel,
      ),
    );
  }
}
