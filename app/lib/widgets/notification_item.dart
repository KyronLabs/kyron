// lib/widgets/notification_item.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import '../models/notification_model.dart';
import '../utils/notification_text.dart';
import 'gift_sheet.dart';
import 'post_action_colors.dart';
import 'verified_badge.dart';

/// One thing somebody did, as a row.
///
/// A long press slides the row left and shows Delete. What it deletes is not
/// the like or the follow -- that would undo what somebody did -- but the
/// wish not to see the row again, which the server remembers. [onDelete] is
/// what carrying that wish out looks like here; without one the row does
/// not move.
class NotificationItem extends StatefulWidget {
  final NotificationModel notification;

  /// The row as a whole: the reply it is about, else the post, else the
  /// person.
  final VoidCallback onTap;

  /// The person's face and name: their profile.
  final VoidCallback? onActor;

  /// The picture at the end: the post.
  final VoidCallback? onPost;

  /// The words quoted under the action, when they are a reply's: that reply.
  final VoidCallback? onContent;

  /// Long press slides the row aside for this. Null leaves the row alone.
  final VoidCallback? onDelete;

  /// Which row of the list is aside, by id, shared by every row on the
  /// screen. A row long-pressed claims it; a long-press on another row -- or
  /// the list being scrolled -- hands it back. Null leaves the row to keep
  /// its own counsel.
  final ValueNotifier<String?>? reveal;

  const NotificationItem({
    super.key,
    required this.notification,
    required this.onTap,
    this.onActor,
    this.onPost,
    this.onContent,
    this.onDelete,
    this.reveal,
  });

  @override
  State<NotificationItem> createState() => _NotificationItemState();
}

/// Each part of a row opens its own page -- the face and the name the
/// person, the picture the post, a reply's words the reply -- and the rest
/// of the row what the row is about. One target for the whole row sent a
/// tap on somebody's face to a post.
class _NotificationItemState extends State<NotificationItem> {
  late final _name = TapGestureRecognizer();

  NotificationModel get notification => widget.notification;
  VoidCallback get onTap => widget.onTap;

  /// How far the row slides, and how wide the Delete strip behind it is.
  static const _revealWidth = 64.0;

  bool _revealed = false;

  /// How far the reader has dragged the row themselves, on top of where the
  /// long press or the snap put it. Rightwards when the row is aside and is
  /// being dragged home; leftwards when a closed row is being dragged open.
  double _dragOffset = 0;

  /// While a drag is under way the row follows the finger exactly, so the
  /// AnimatedContainer's own 200ms is switched off for the moment.
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    widget.reveal?.addListener(_revealChanged);
  }

  @override
  void didUpdateWidget(covariant NotificationItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reveal != widget.reveal) {
      oldWidget.reveal?.removeListener(_revealChanged);
      widget.reveal?.addListener(_revealChanged);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    widget.reveal?.removeListener(_revealChanged);
    super.dispose();
  }

  void _reveal() {
    // The same tick the drag's detent pays: however the row is opened,
    // opening it is one felt moment.
    HapticFeedback.selectionClick();
    setState(() => _revealed = true);
    widget.reveal?.value = notification.id;
  }

  void _collapse() {
    setState(() {
      _revealed = false;
      _dragOffset = 0;
    });
    if (widget.reveal?.value == notification.id) {
      widget.reveal?.value = null;
    }
  }

  /// Another row slid aside, or the list was scrolled: this one goes back
  /// with them, unless it is the one the reader asked for.
  void _revealChanged() {
    if (widget.reveal?.value == notification.id || !_revealed) return;
    setState(() {
      _revealed = false;
      _dragOffset = 0;
    });
  }

  void _dragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragging = true;
      _dragOffset = (_dragOffset + details.delta.dx).clamp(
        _revealed ? 0.0 : -_revealWidth,
        _revealed ? _revealWidth : 0.0,
      );
    });
  }

  void _dragEnd(DragEndDetails details) {
    final wasRevealed = _revealed;
    setState(() {
      _dragging = false;
      // Past halfway the drag completes what it started; short of it the row
      // springs back to where it was.
      _revealed = _revealed
          ? _dragOffset < _revealWidth / 2
          : -_dragOffset > _revealWidth / 2;
      _dragOffset = 0;
    });
    // The detent: the row speaks when it settles open or shut, never while
    // the finger drags.
    if (_revealed != wasRevealed) {
      HapticFeedback.selectionClick();
    }
    if (_revealed) {
      widget.reveal?.value = notification.id;
    } else if (widget.reveal?.value == notification.id) {
      widget.reveal?.value = null;
    }
  }

  void _dragCancel() {
    if (!_dragging) return;
    setState(() {
      _dragging = false;
      _dragOffset = 0;
    });
  }

  IconData get _badge => switch (notification.type) {
        NotificationType.like => Iconsax.heart_copy,
        NotificationType.comment => Iconsax.message_copy,
        NotificationType.follow => Iconsax.user_add_copy,
        NotificationType.repost => Iconsax.repeat_copy,
        NotificationType.mention => Iconsax.tag_user_copy,
        NotificationType.account => Iconsax.shield_tick_copy,
        NotificationType.report => Iconsax.flag_copy,
        NotificationType.gift => Iconsax.gift_copy,
        // Wallet rows render as Kyron's own and never reach this badge,
        // but the switch must still name them.
        NotificationType.purchase => Iconsax.coin_1,
        NotificationType.refund => Iconsax.minus_cirlce_copy,
        NotificationType.withdrawal => Iconsax.send_2_copy,
      };

  Color _badgeColor(ColorScheme scheme) => switch (notification.type) {
        NotificationType.like => const Color(0xFFE0245E),
        NotificationType.repost => const Color(0xFF17BF63),
        NotificationType.gift => const Color(0xFFFFB800),
        // Wallet rows speak the post actions' language: money in is the
        // repost's green, money back out the like's red.
        NotificationType.purchase => PostActionColors.repost,
        NotificationType.refund => PostActionColors.like,
        _ => scheme.primary,
      };

  @override
  Widget build(BuildContext context) {
    final Widget row = notification.fromKyron
        ? _FromKyron(
            notification,
            onTap: _revealed ? _collapse : onTap,
            onLongPress: widget.onDelete == null ? null : _reveal,
          )
        : _personRow(context);
    if (widget.onDelete == null) return row;

    return ClipRect(
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: _revealWidth,
            child: ColoredBox(
              // The like's red, the same red a heart turns: the app's one
              // red for undoing something.
              color: PostActionColors.like,
              child: IconButton(
                key: ValueKey('notification-delete-${notification.id}'),
                onPressed: widget.onDelete,
                icon: const Icon(Iconsax.trash_copy),
                color: Colors.white,
                tooltip: AppLocalizations.of(context)
                    .ui('ui_notif_delete', 'Delete'),
              ),
            ),
          ),
          AnimatedContainer(
            duration:
                _dragging ? Duration.zero : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(
              -(_revealed ? _revealWidth : 0.0) + _dragOffset,
              0,
              0,
            ),
            child: GestureDetector(
              // The row slides under the reader's finger: leftwards to bring
              // Delete out without a long press, rightwards to send it back.
              onHorizontalDragUpdate: _dragUpdate,
              onHorizontalDragEnd: _dragEnd,
              onHorizontalDragCancel: _dragCancel,
              child: row,
            ),
          ),
        ],
      ),
    );
  }

  Widget _personRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final actor = notification.actor ?? const NotificationActor(id: '');
    final snippet = notification.content ?? notification.postSnippet;
    final gift =
        notification.type == NotificationType.gift ? notification.gift : null;

    return InkWell(
      onTap: _revealed ? _collapse : onTap,
      onLongPress: widget.onDelete == null ? null : _reveal,
      child: Container(
        // Unread rows are tinted rather than dotted: the whole row reads at a
        // glance, where a dot has to be looked for. The tint is blended onto
        // the surface rather than laid over nothing, because a see-through
        // row lets the Delete strip behind it show through.
        color: Color.alphaBlend(
          notification.isRead
              ? Colors.transparent
              : scheme.primary.withValues(alpha: 0.06),
          scheme.surface,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: SpacingTokens.space16,
          vertical: SpacingTokens.space12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              key: ValueKey('notification-actor-${notification.id}'),
              onTap: widget.onActor,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: scheme.primary.withValues(alpha: 0.15),
                    foregroundImage: actor.avatarUrl == null
                        ? null
                        : NetworkImage(actor.avatarUrl!),
                    child: Icon(
                      Iconsax.user_copy,
                      size: 18,
                      color: scheme.primary,
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: gift != null
                        ? _GiftBadge(type: gift.type)
                        : Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: _badgeColor(scheme),
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: scheme.surface, width: 2),
                            ),
                            child: Icon(_badge, size: 10, color: Colors.white),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SpacingTokens.space12),
            // Expanded, because a Row gives a non-flex child unbounded width
            // and the ellipsis would never engage on a long name.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: actor.label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                          recognizer: widget.onActor == null
                              ? null
                              : (_name..onTap = widget.onActor),
                        ),
                        if (actor.verified)
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 3),
                              child: VerifiedBadge(
                                size: VerifiedBadge.sizeFor(
                                  TypographyTokens.fontSize3,
                                ),
                              ),
                            ),
                          ),
                        TextSpan(
                          text:
                              ' ${notificationAction(l10n, notification.type, gift: notification.gift)}',
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: TypographyTokens.fontSize3,
                      color: scheme.onSurface,
                    ),
                  ),
                  if (snippet != null && snippet.isNotEmpty) ...[
                    const SizedBox(height: SpacingTokens.space4),
                    GestureDetector(
                      key: ValueKey('notification-content-${notification.id}'),
                      onTap: widget.onContent,
                      child: Text(
                        snippet,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: TypographyTokens.fontSize2,
                          color: scheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: SpacingTokens.space8),
            Text(
              notification.displayTimestamp,
              style: TextStyle(
                fontSize: TypographyTokens.fontSize1,
                color: scheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            // At the very end, what it was about: the post's picture, with
            // the gift on its corner if it was given one -- or, on a post of
            // words alone, the gift by itself.
            if (notification.postImage != null) ...[
              const SizedBox(width: SpacingTokens.space12),
              GestureDetector(
                key: ValueKey('notification-post-${notification.id}'),
                onTap: widget.onPost,
                child: _PostPicture(
                  url: notification.postImage!,
                  gift: gift?.type,
                ),
              ),
            ] else if (gift != null) ...[
              const SizedBox(width: SpacingTokens.space8),
              GiftArt(type: gift.type, size: 32),
            ],
          ],
        ),
      ),
    );
  }
}

/// The post a row is about, by its picture: a small rounded square at the
/// end of the row, with the gift it was given sitting on its corner.
class _PostPicture extends StatelessWidget {
  final String url;
  final String? gift;

  const _PostPicture({required this.url, this.gift});

  /// The square's side, and how far the gift hangs off its corner.
  static const side = 44.0;
  static const overhang = 8.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final placeholder = ColoredBox(
      color: scheme.onSurface.withValues(alpha: 0.06),
      child: const SizedBox.expand(),
    );

    final picture = ClipRRect(
      borderRadius: BorderRadius.circular(RadiusTokens.radiusMd),
      child: SizedBox.square(
        dimension: side,
        child: Image(
          // Decoded at the size it is drawn: a feed's worth of full-size
          // photographs for 44-point squares is how a list runs out of
          // memory.
          image: ResizeImage(
            NetworkImage(url),
            width: (side * dpr).round(),
            policy: ResizeImagePolicy.fit,
          ),
          fit: BoxFit.cover,
          // A square of the page's own tint while it loads or if it cannot,
          // so the row keeps its shape either way.
          frameBuilder: (context, child, frame, synchronous) =>
              frame == null && !synchronous ? placeholder : child,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      ),
    );

    if (gift == null) return ExcludeSemantics(child: picture);
    return ExcludeSemantics(
      // The square alone takes the room, so every row's picture lines up
      // whether or not a gift hangs off it.
      child: SizedBox.square(
        dimension: side,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            picture,
            Positioned(
              right: -overhang,
              bottom: -overhang,
              child: GiftArt(type: gift!, size: 26),
            ),
          ],
        ),
      ),
    );
  }
}

/// A gift row's badge: the gift's own picture on the avatar, where the other
/// rows have an icon on a colour.
class _GiftBadge extends StatelessWidget {
  final String type;

  const _GiftBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: scheme.surface,
        shape: BoxShape.circle,
      ),
      child: GiftArt(type: type, size: 16),
    );
  }
}

/// A row from Kyron: a decision about this account, an appeal answered, or
/// what came of something it reported. No face, because nobody is named --
/// the team decides as Kyron -- and the words are the reader's language.
class _FromKyron extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  /// Long press, when the row can be dismissed at all.
  final VoidCallback? onLongPress;

  const _FromKyron(this.notification, {required this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final text = moderationText(
      l10n,
      notification,
      locale: Localizations.maybeLocaleOf(context)?.toLanguageTag(),
    );
    final report = notification.type == NotificationType.report;
    final failedWithdrawal = notification.withdrawal?.failed ?? false;
    final rowColor = switch (notification.type) {
      NotificationType.purchase => PostActionColors.repost,
      NotificationType.refund => PostActionColors.like,
      NotificationType.withdrawal =>
        failedWithdrawal ? PostActionColors.like : PostActionColors.repost,
      _ => scheme.primary,
    };

    return InkWell(
      key: ValueKey('notification-kyron-${notification.id}'),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        color: Color.alphaBlend(
          notification.isRead
              ? Colors.transparent
              : scheme.primary.withValues(alpha: 0.06),
          scheme.surface,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: SpacingTokens.space16,
          vertical: SpacingTokens.space12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: rowColor.withValues(alpha: 0.12),
              child: Icon(
                switch (notification.type) {
                  NotificationType.report => Iconsax.flag_copy,
                  NotificationType.purchase => Iconsax.coin_1,
                  NotificationType.refund => Iconsax.minus_cirlce_copy,
                  NotificationType.withdrawal => failedWithdrawal
                      ? Iconsax.close_circle_copy
                      : Iconsax.tick_circle_copy,
                  _ => Iconsax.shield_tick_copy,
                },
                size: 20,
                color: rowColor,
              ),
            ),
            const SizedBox(width: SpacingTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.headline,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: TypographyTokens.fontSize3,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  if (text.detail != null) ...[
                    const SizedBox(height: SpacingTokens.space4),
                    Text(
                      text.detail!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: TypographyTokens.fontSize2,
                        color: scheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: SpacingTokens.space8),
            Text(
              notification.displayTimestamp,
              style: TextStyle(
                fontSize: TypographyTokens.fontSize1,
                color: scheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
