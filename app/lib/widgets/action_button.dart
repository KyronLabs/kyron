// lib/widgets/action_button.dart
import 'package:flutter/material.dart';
import 'package:kyron_design_system/kyron_design_system.dart';
import 'hairline.dart';

/// How much visual weight an [ActionButton] carries.
enum ActionButtonKind {
  /// Solid accent. The one thing on the screen you are meant to press.
  primary,

  /// Accent on a tinted ground. A real action, but not the only one.
  tonal,

  /// A hairline outline. Secondary, or destructive-adjacent.
  outlined,
}

/// The app's button.
///
/// Every button in Kyron should be this one. It exists because the buttons had
/// drifted into four shapes: the design system's `OutlinedButton` and
/// `ElevatedButton` themes both set `minimumSize: Size.fromHeight(48)`, which
/// is Flutter's way of writing *infinite width* -- correct for the single
/// full-width call to action at the bottom of an auth screen, and the reason
/// "Edit profile" grew to swallow the whole profile header.
///
/// The proportions here are Material 3's own, which is what the composer's
/// "Write a text post instead" button was already getting by using a plain
/// `FilledButton.icon`: a 40-tall stadium, 18-pixel icon, eight-pixel gap, and
/// asymmetric padding so the icon does not crowd the leading edge.
///
/// Use [expand] for the full-width case. It is the login button, exactly --
/// 40 tall, a stadium, its label 15 Medium -- and nothing in the app is 48:
/// see "The one height" in the design system's frontend/components/
/// buttons.md, and the button-height check in test/design_system_test.dart.
class ActionButton extends StatelessWidget {
  final String label;

  /// Null gives a text-only button, at the same height.
  final IconData? icon;

  /// Null disables the button, visibly.
  final VoidCallback? onPressed;

  final ActionButtonKind kind;

  /// Fill the available width and stand 48 tall: the primary call to action at
  /// the foot of a form.
  final bool expand;

  /// Swaps the label for a spinner and stops presses, without the button
  /// changing size.
  final bool busy;

  /// Paints the label, icon and outline in the error colour.
  final bool destructive;

  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = ActionButtonKind.primary,
    this.expand = false,
    this.busy = false,
    this.destructive = false,
    this.compact = false,
    this.paddedTarget = false,
  });

  /// Shorter, for a button that sits inside a row of content rather than
  /// under it -- Follow beside a name, Join beside a community. At [height]
  /// these were taller than the two lines of text they sat next to and read
  /// as the loudest thing on the screen.
  final bool compact;

  /// Keep the visible pill height while extending hit testing to 48 points.
  final bool paddedTarget;

  /// The height of a non-[expand] button. Anything placed beside one -- an
  /// icon button in a header row, say -- should match it.
  static const double height = 40;

  /// The height of a [compact] one.
  static const double compactHeight = 32;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onPressed = busy ? null : this.onPressed;

    final foreground = destructive
        ? scheme.error
        : switch (kind) {
            ActionButtonKind.primary => scheme.onPrimary,
            ActionButtonKind.tonal => scheme.primary,
            ActionButtonKind.outlined => scheme.onSurface,
          };

    final style = ButtonStyle(
      // Full width is the login button, exactly: the theme's 40, never the
      // 48 this once was (design-system frontend/components/buttons.md,
      // "The one height").
      minimumSize: WidgetStatePropertyAll(
        expand
            ? const Size.fromHeight(height)
            : Size(0, compact ? compactHeight : height),
      ),
      // Without this the 48-tall minimum from the theme is still enforced by
      // the tap target, which leaves an invisible band above and below.
      tapTargetSize: paddedTarget
          ? MaterialTapTargetSize.padded
          : MaterialTapTargetSize.shrinkWrap,
      padding: WidgetStatePropertyAll(
        expand
            ? const EdgeInsets.symmetric(horizontal: 24)
            : compact
                ? EdgeInsetsDirectional.only(
                    start: icon == null ? 14 : 10,
                    end: 14,
                  )
                : EdgeInsetsDirectional.only(
                    start: icon == null ? 20 : 16,
                    end: 20,
                  ),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      // The theme's typeface, named: a button's label does not inherit one,
      // and without it every button was drawn in the platform's font rather
      // than Inter.
      textStyle: WidgetStatePropertyAll(
        TextStyle(
          fontFamily: Theme.of(context).textTheme.labelLarge?.fontFamily,
          // Full width: the login button's 15 Medium. In a row: 14, or 13
          // compact, Semibold, so a short label still reads as a button.
          fontSize: expand
              ? TypographyTokens.fontSize3
              : compact
                  ? 13
                  : 14,
          fontWeight: expand ? FontWeight.w500 : FontWeight.w600,
        ),
      ),
      splashFactory: NoSplash.splashFactory,
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? foreground.withValues(alpha: 0.38)
            : foreground,
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        final disabled = states.contains(WidgetState.disabled);
        final base = switch (kind) {
          ActionButtonKind.primary =>
            destructive ? scheme.errorContainer : scheme.primary,
          ActionButtonKind.tonal => scheme.primary.withValues(alpha: 0.12),
          ActionButtonKind.outlined => Colors.transparent,
        };
        return disabled && kind == ActionButtonKind.primary
            ? scheme.onSurface.withValues(alpha: 0.12)
            : base;
      }),
      // One device pixel, like every other line in the app. It was a
      // logical pixel -- three device pixels on most phones -- which drew
      // "Edit profile" in a ring heavier than the hairlines around it.
      // A touch darker than before, so the thinner line still reads.
      side: kind == ActionButtonKind.outlined
          ? WidgetStatePropertyAll(
              BorderSide(
                width: hairlineWidth(context),
                color: (destructive ? scheme.error : scheme.outline).withValues(
                  alpha: 0.55,
                ),
              ),
            )
          : const WidgetStatePropertyAll(BorderSide.none),
      elevation: const WidgetStatePropertyAll(0),
      animationDuration: MotionTokens.micro,
    );

    // A fixed-size spinner in place of the label, rather than shrinking the
    // button to fit one: a control that changes width when pressed moves
    // whatever sits beside it.
    final child = busy
        ? SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);

    final button = icon == null
        ? TextButton(onPressed: onPressed, style: style, child: child)
        : TextButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 18),
            label: child,
          );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// A round icon-only button sized to sit beside an [ActionButton].
///
/// [IconButton] defaults to a 48-pixel tap target, so one placed next to a
/// 40-tall button pushes the row taller than the button it accompanies and
/// looks misaligned. This matches the height and keeps the target square.
class ActionIconButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onPressed;

  /// Read out by screen readers, and shown on a long press.
  final String tooltip;

  final bool outlined;

  /// A filled circle with a hairline round it, rather than an empty ring:
  /// the shape a row of buttons beside a filled one reads as part of.
  final bool filled;

  /// Its diameter. Matched by the caller to whatever button it sits beside,
  /// so a row of them is one height.
  final double size;

  /// Shows a spinner in place of the glyph and refuses further taps, the same
  /// way [ActionButton] does. An icon button that fires a request needs it as
  /// much as a labelled one: without it a slow tap looks like a dead control.
  final bool busy;

  const ActionIconButton({
    super.key,
    required this.icon,
    this.iconColor,
    required this.onPressed,
    required this.tooltip,
    this.outlined = true,
    this.filled = false,
    this.size = ActionButton.height,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkWell(
          onTap: busy ? null : onPressed,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? scheme.surfaceContainerHighest : null,
              border: filled
                  ? Border.fromBorderSide(postRule(scheme))
                  : outlined
                      ? Border.all(color: scheme.outline.withValues(alpha: 0.4))
                      : null,
            ),
            alignment: Alignment.center,
            child: busy
                ? SizedBox.square(
                    dimension: size * 0.4,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.onSurface,
                    ),
                  )
                : Icon(icon,
                    size: size * 0.45, color: iconColor ?? scheme.onSurface),
          ),
        ),
      ),
    );
  }
}
