import '../l10n/app_localizations.dart';

// lib/screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../models/notification_model.dart';
import '../providers/auth_provider.dart';
import '../providers/notifications_provider.dart';
import '../routes.dart';
import '../widgets/empty_state.dart';
import '../widgets/hairline.dart';
import '../widgets/notification_item.dart';
import '../widgets/section_tabs.dart';
import '../widgets/skeleton.dart';
import '../widgets/kyron_app_bar.dart';
import 'wallet_transactions_screen.dart';

/// What other people did to your posts and your account.
///
/// This used to generate twenty rows on a 300ms timer -- @user0 through
/// @user19, half of them saying "Great post!" about snow leopards -- so the
/// screen looked identical on a fresh account, a busy one and a dead API.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  /// Null is All. Reposts have no tab of their own and show up under it.
  static const _tabKinds = <NotificationType?>[
    null,
    NotificationType.like,
    NotificationType.comment,
    NotificationType.mention,
    NotificationType.follow,
  ];

  late final TabController _tabs = TabController(
    length: _tabKinds.length,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    // Opening the screen is what clears the badge. Fired once, not per tab.
    _markSeen();
  }

  Future<void> _markSeen() async {
    try {
      await ref.read(notificationsRepositoryProvider).markSeen();
    } catch (_) {
      // The badge staying up is not worth interrupting the screen for; the
      // list itself reports anything that actually failed to load.
      return;
    }
    if (mounted) ref.invalidate(unreadNotificationsProvider);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KyronAppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy),
          onPressed: () => Navigator.pop(context),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        title: Text(AppLocalizations.of(context).notifications),
      ),
      body: Column(
        children: [
          SectionTabs(
            controller: _tabs,
            labels: [
              AppLocalizations.of(context).ui('ui_notif_tab_all', 'All'),
              AppLocalizations.of(context).ui('ui_notif_tab_likes', 'Likes'),
              AppLocalizations.of(context)
                  .ui('ui_notif_tab_replies', 'Replies'),
              AppLocalizations.of(context)
                  .ui('ui_notif_tab_mentions', 'Mentions'),
              AppLocalizations.of(context)
                  .ui('ui_notif_tab_follows', 'Follows'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                for (final kind in _tabKinds) _NotificationList(kind: kind),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationList extends ConsumerStatefulWidget {
  final NotificationType? kind;

  const _NotificationList({required this.kind});

  @override
  ConsumerState<_NotificationList> createState() => _NotificationListState();
}

class _NotificationListState extends ConsumerState<_NotificationList> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(notificationListProvider(widget.kind).notifier).loadMore();
    }
  }

  /// The reader does not want this row again. The tab it was dismissed from
  /// let go of it at once; every other loaded tab follows, and the badge is
  /// recounted. A tab not loaded yet needs none of this -- the server holds
  /// the dismissal and leaves the row out on its own.
  Future<void> _delete(NotificationModel row) async {
    final dismissed = await ref
        .read(notificationListProvider(widget.kind).notifier)
        .dismiss(row.id);
    if (!dismissed || !mounted) return;
    for (final kind in _NotificationsScreenState._tabKinds) {
      if (kind == widget.kind) continue;
      final provider = notificationListProvider(kind);
      if (!ref.exists(provider)) continue;
      ref.read(provider.notifier).hide(row.id);
    }
    ref.invalidate(unreadNotificationsProvider);
  }

  void _open(NotificationModel row) {
    // Kyron's rows: what was decided is under Account status, and what came
    // of a report is with the rest of the reader's reports. The wallet rows
    // open the wallet, where the balance and the adjustments live.
    if (row.type == NotificationType.account) {
      Navigator.pushNamed(context, Routes.accountStatus);
      return;
    }
    if (row.type == NotificationType.report) {
      Navigator.pushNamed(context, Routes.yourReports);
      return;
    }
    if (row.type == NotificationType.purchase ||
        row.type == NotificationType.refund) {
      final order = row.wallet?.orderId;
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => WalletTransactionsScreen(
            userId: ref.read(currentAuthUserProvider)?.id ?? '',
            focus: WalletTransactionFocus(
              orderId: (order == null || order.isEmpty) ? null : order,
            ),
          ),
        ),
      );
      return;
    }
    if (row.type == NotificationType.withdrawal) {
      final withdrawalId = row.withdrawal?.withdrawalId;
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => WalletTransactionsScreen(
            userId: ref.read(currentAuthUserProvider)?.id ?? '',
            focus: WalletTransactionFocus(
              withdrawalId: (withdrawalId == null || withdrawalId.isEmpty)
                  ? null
                  : withdrawalId,
            ),
          ),
        ),
      );
      return;
    }
    // A reply, or something in one: that reply, with its conversation.
    if (row.commentId != null) {
      _openComment(row);
      return;
    }
    if (_hasPost(row)) {
      _openPost(row);
      return;
    }
    _openActor(row);
  }

  bool _hasPost(NotificationModel row) =>
      row.postId != null && row.postId!.isNotEmpty;

  void _openPost(NotificationModel row) =>
      Navigator.pushNamed(context, Routes.postDetail, arguments: row.postId);

  void _openComment(NotificationModel row) =>
      Navigator.pushNamed(context, Routes.comment, arguments: row.commentId);

  void _openActor(NotificationModel row) {
    final actor = row.actor;
    if (actor == null || actor.id.isEmpty) return;
    openProfile(context, username: actor.username, userId: actor.id);
  }

  EmptyState _empty() => switch (widget.kind) {
        NotificationType.like => EmptyState(
            art: EmptyArt.likes,
            title: AppLocalizations.of(context).literalnoLikesYet,
            detail: AppLocalizations.of(context).notificationLikesDetail,
          ),
        NotificationType.comment => EmptyState(
            art: EmptyArt.messages,
            title: AppLocalizations.of(context).literalnoRepliesYet,
            detail: AppLocalizations.of(context).notificationRepliesDetail,
          ),
        NotificationType.follow => EmptyState(
            art: EmptyArt.people,
            title: AppLocalizations.of(context).literalnoNewFollowers,
            detail: AppLocalizations.of(context).notificationFollowersDetail,
          ),
        NotificationType.mention => EmptyState(
            art: EmptyArt.messages,
            title: AppLocalizations.of(context)
                .ui('ui_notif_no_mentions', 'No mentions yet'),
            detail: AppLocalizations.of(context).ui(
              'ui_notif_no_mentions_detail',
              'When somebody writes your @handle in a post or a reply, it shows up here.',
            ),
          ),
        NotificationType.repost => EmptyState(
            art: EmptyArt.posts,
            title: AppLocalizations.of(context).literalnoRepostsYet,
            detail: AppLocalizations.of(context).notificationRepostsDetail,
          ),
        // Not tabs of their own: they are under All.
        NotificationType.account ||
        NotificationType.report ||
        NotificationType.gift ||
        NotificationType.purchase ||
        NotificationType.refund ||
        NotificationType.withdrawal ||
        null =>
          EmptyState(
            art: EmptyArt.caughtUp,
            title: AppLocalizations.of(context).literalyouAreAllCaughtUp,
            detail: AppLocalizations.of(context).notificationEmptyDetail,
          ),
      };

  /// Today, Yesterday, This week, Older -- in that order, skipping any that
  /// hold nothing. Built from the list rather than from a fixed set of keys,
  /// so a heading never appears above an empty group.
  List<(String, List<NotificationModel>)> _grouped(
    List<NotificationModel> rows,
  ) {
    final groups = <String, List<NotificationModel>>{};
    for (final row in rows) {
      groups.putIfAbsent(row.groupKey, () => []).add(row);
    }
    const order = ['Today', 'Yesterday', 'This week', 'Older'];
    return [
      for (final key in order)
        if (groups[key] != null) (key, groups[key]!),
    ];
  }

  /// A group's heading in the reader's language. The keys stay English: they
  /// are what the rows are grouped by, not what is shown.
  String _heading(String key) {
    final l10n = AppLocalizations.of(context);
    return switch (key) {
      'Today' => l10n.ui('ui_notif_today', 'Today'),
      'Yesterday' => l10n.ui('ui_notif_yesterday', 'Yesterday'),
      'This week' => l10n.ui('ui_notif_this_week', 'This week'),
      _ => l10n.ui('ui_notif_older', 'Older'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final state = ref.watch(notificationListProvider(widget.kind));
    final notifier = ref.read(notificationListProvider(widget.kind).notifier);

    if (state.loadingFirstPage) return SkeletonList.notifications();

    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: notifier.refresh,
        child: (state.error != null
                ? EmptyState.failed(
                    title: AppLocalizations.of(context)
                        .literalcouldNotLoadNotifications,
                    detail: state.error!,
                    onAction: notifier.refresh,
                  )
                : _empty())
            .scrollable,
      );
    }

    final groups = _grouped(state.items);

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: groups.length + (state.loadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= groups.length) {
            return const Padding(
              padding: EdgeInsets.all(SpacingTokens.space16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final (heading, rows) = groups[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SpacingTokens.space16,
                  SpacingTokens.space16,
                  SpacingTokens.space16,
                  SpacingTokens.space8,
                ),
                child: Text(
                  _heading(heading).toUpperCase(),
                  style: TextStyle(
                    fontSize: TypographyTokens.fontSize1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: scheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ),
              for (final row in rows) ...[
                NotificationItem(
                  notification: row,
                  onTap: () => _open(row),
                  onActor: row.actor == null ? null : () => _openActor(row),
                  onPost: _hasPost(row) ? () => _openPost(row) : null,
                  onContent:
                      row.commentId == null ? null : () => _openComment(row),
                  onDelete: () => _delete(row),
                ),
                const Hairline(),
              ],
            ],
          );
        },
      ),
    );
  }
}
