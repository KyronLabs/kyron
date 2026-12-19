// lib/screens/post_analytics_screen.dart
import '../config/financial_features.dart';
import 'package:flutter/material.dart';
import 'package:kyron_app/widgets/kyron_progress_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../models/post_comment.dart';
import '../providers/feed_provider.dart';
import '../utils/api_error_message.dart';
import '../utils/format_count.dart';
import '../widgets/gift_sheet.dart';
import '../widgets/kyron_app_bar.dart';
import '../l10n/app_localizations.dart';

final postAnalyticsProvider = StateNotifierProvider.family<
    PostAnalyticsNotifier,
    AsyncValue<PostAnalytics>,
    String>((ref, postId) => PostAnalyticsNotifier(ref, postId));

class PostAnalyticsNotifier extends StateNotifier<AsyncValue<PostAnalytics>> {
  final Ref _ref;
  final String _postId;

  PostAnalyticsNotifier(this._ref, this._postId) : super(const AsyncLoading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncLoading();
    try {
      state = AsyncData(
        await _ref.read(feedRepositoryProvider).analytics(_postId),
      );
    } catch (e, st) {
      state = AsyncError(describeApiError(e, sessionIsLive: true), st);
    }
  }
}

/// How one of your posts is doing. Only its author can open this -- the API
/// answers 404 to anyone else, so a reach figure is never handed out.
class PostAnalyticsScreen extends ConsumerWidget {
  final String postId;

  const PostAnalyticsScreen({super.key, required this.postId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(postAnalyticsProvider(postId));

    return Scaffold(
      appBar: KyronAppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy),
          onPressed: () => Navigator.pop(context),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        title: Text(AppLocalizations.of(context).postAnalytics),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.refresh_copy, size: 20),
            tooltip: 'Refresh',
            onPressed: ref.read(postAnalyticsProvider(postId).notifier).load,
          ),
        ],
      ),
      body: SafeArea(
        child: state.when(
          loading: () => Center(child: CircularProgressIndicator()),
          error: (error, _) => _Failed(
            message: '$error',
            onRetry: ref.read(postAnalyticsProvider(postId).notifier).load,
          ),
          data: (report) => _Report(report: report),
        ),
      ),
    );
  }
}

class _Report extends StatelessWidget {
  final PostAnalytics report;

  const _Report({required this.report});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rate = report.engagementRate;

    return ListView(
      padding: const EdgeInsets.all(SpacingTokens.space20),
      children: [
        // Equal heights: the Viewers tile carries a note and the others do
        // not, and two tiles of different heights side by side looked like a
        // layout that had slipped.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Tile(
                  icon: Iconsax.eye_copy,
                  value: formatCount(report.views),
                  label: AppLocalizations.of(context)
                      .ui('analytics_viewers', 'Viewers'),
                  // Said plainly, because "views" usually means opens and this
                  // does not: the same person refreshing is still one viewer.
                  note: AppLocalizations.of(context).ui(
                    'analytics_distinct_people_not_opens',
                    'Distinct people, not opens',
                  ),
                ),
              ),
              const SizedBox(width: SpacingTokens.space12),
              Expanded(
                child: _Tile(
                  icon: Iconsax.heart_copy,
                  value: formatCount(report.likes),
                  label: AppLocalizations.of(context)
                      .ui('analytics_likes', 'Likes'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: SpacingTokens.space12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Tile(
                  icon: Iconsax.message_text_copy,
                  value: formatCount(report.comments),
                  label: AppLocalizations.of(context)
                      .ui('analytics_comments', 'Comments'),
                ),
              ),
              const SizedBox(width: SpacingTokens.space12),
              Expanded(
                child: _Tile(
                  icon: Iconsax.archive_add_copy,
                  value: formatCount(report.saves),
                  label: AppLocalizations.of(context)
                      .ui('analytics_saves', 'Saves'),
                ),
              ),
            ],
          ),
        ),
        if (financialFeaturesEnabled) ...[
          const SizedBox(height: SpacingTokens.space24),
          _Heading(AppLocalizations.of(context).ui('analytics_gifts', 'GIFTS')),
          const SizedBox(height: SpacingTokens.space12),
          _Gifts(report: report),
        ],
        const SizedBox(height: SpacingTokens.space20),
        _Row(
          label: AppLocalizations.of(context)
              .ui('analytics_engagement', 'Engagement'),
          // Null, not 0%, when nobody has seen it: a rate over zero viewers is
          // unknown, and "0%" reads as "nobody engaged" rather than "nobody
          // looked".
          value: rate == null
              ? AppLocalizations.of(context)
                  .ui('analytics_no_viewers_yet', 'No viewers yet')
              : '${(rate * 100).toStringAsFixed(rate >= 0.1 ? 0 : 1)}%',
        ),
        _Row(
          label: AppLocalizations.of(context).ui('analytics_posted', 'Posted'),
          value: _stamp(report.createdAt),
        ),
        const SizedBox(height: SpacingTokens.space24),
        _Heading(
          AppLocalizations.of(context)
              .ui('analytics_viewers_per_day', 'VIEWERS PER DAY'),
        ),
        const SizedBox(height: SpacingTokens.space12),
        if (report.timeline.isEmpty)
          Text(
            AppLocalizations.of(context).ui(
              'analytics_nobody_opened_post',
              'Nobody has opened this post yet.',
            ),
            style: TextStyle(color: scheme.onSurface.withValues(alpha: .6)),
          )
        else
          _Timeline(days: report.timeline),
      ],
    );
  }

  static String _stamp(DateTime at) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${at.day} ${months[at.month - 1]} ${at.year}';
  }
}

/// A small capitalised section label.
class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: TypographyTokens.fontSize1,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .5),
      ),
    );
  }
}

/// What the post was given: how many gifts, what they carried and from how
/// many people, then each kind with its own picture.
///
/// The post page has said "5 gifts" since gifts arrived; this is the only
/// place its author could not see them, which is the one place they were
/// looking for what their post earned.
class _Gifts extends StatelessWidget {
  final PostAnalytics report;

  const _Gifts({required this.report});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    if (report.gifts == 0) {
      return Text(
        l10n.ui(
          'analytics_no_gifts_yet',
          'Nobody has sent this post a gift yet.',
        ),
        style: TextStyle(color: scheme.onSurface.withValues(alpha: .6)),
      );
    }

    return Container(
      padding: const EdgeInsets.all(SpacingTokens.space16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(RadiusTokens.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _Figure(
                  value: formatCount(report.gifts),
                  label: report.gifts == 1
                      ? l10n.ui('analytics_gift', 'Gift')
                      : l10n.ui('analytics_gifts_label', 'Gifts'),
                ),
              ),
              Expanded(
                child: _Figure(
                  value: formatCount(report.giftCoins),
                  label: l10n.ui('analytics_coins', 'Coins'),
                  leading: const CoinIcon(size: 20),
                ),
              ),
              Expanded(
                child: _Figure(
                  value: formatCount(report.gifters),
                  label: report.gifters == 1
                      ? l10n.ui('analytics_sender', 'Sender')
                      : l10n.ui('analytics_senders', 'Senders'),
                ),
              ),
            ],
          ),
          if (report.giftsByType.isNotEmpty) ...[
            const SizedBox(height: SpacingTokens.space12),
            Divider(height: 1, color: scheme.onSurface.withValues(alpha: .08)),
            const SizedBox(height: SpacingTokens.space4),
            for (final kind in report.giftsByType)
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: SpacingTokens.space8),
                child: Row(
                  children: [
                    GiftArt(type: kind.type, size: 32),
                    const SizedBox(width: SpacingTokens.space12),
                    Expanded(
                      child: Text(
                        kind.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '×${formatCount(kind.count)}',
                      style: TextStyle(
                        color: scheme.onSurface.withValues(alpha: .6),
                      ),
                    ),
                    const SizedBox(width: SpacingTokens.space16),
                    const CoinIcon(size: 16),
                    const SizedBox(width: SpacingTokens.space4),
                    SizedBox(
                      width: 44,
                      child: Text(
                        formatCount(kind.coins),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: SpacingTokens.space4),
          Text(
            l10n.ui(
              'analytics_test_coins',
              'Test coins: they cannot be withdrawn yet.',
            ),
            style: TextStyle(
              fontSize: TypographyTokens.fontSize1,
              color: scheme.onSurface.withValues(alpha: .45),
            ),
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final String value;
  final String label;
  final Widget? leading;

  const _Figure({required this.value, required this.label, this.leading});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: SpacingTokens.space4),
            ],
            Text(
              value,
              style: const TextStyle(
                fontSize: TypographyTokens.fontSize6,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: TypographyTokens.fontSize2,
            color: scheme.onSurface.withValues(alpha: .7),
          ),
        ),
      ],
    );
  }
}

/// A bar per day, scaled against the busiest one.
class _Timeline extends StatelessWidget {
  final List<DailyViews> days;

  const _Timeline({required this.days});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final peak = days.fold<int>(1, (a, d) => d.views > a ? d.views : a);

    return Column(
      children: [
        for (final day in days)
          Padding(
            padding: const EdgeInsets.only(bottom: SpacingTokens.space8),
            child: Row(
              children: [
                SizedBox(
                  width: 76,
                  child: Text(
                    day.date,
                    style: TextStyle(
                      fontSize: TypographyTokens.fontSize1,
                      color: scheme.onSurface.withValues(alpha: .6),
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(RadiusTokens.radius4),
                    child: KyronProgressBar(
                      value: day.views / peak,
                      minHeight: 10,
                      backgroundColor: scheme.surfaceContainerHigh,
                      color: scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: SpacingTokens.space12),
                SizedBox(
                  width: 36,
                  child: Text(
                    formatCount(day.views),
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: TypographyTokens.fontSize1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String? note;

  const _Tile({
    required this.icon,
    required this.value,
    required this.label,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(SpacingTokens.space16),
      decoration: BoxDecoration(
        // A tile is a tile rather than four numbers floating on the page,
        // and one step off the page is enough to say so.
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(RadiusTokens.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(height: SpacingTokens.space8),
          Text(
            value,
            style: const TextStyle(
              fontSize: TypographyTokens.fontSize6,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: TypographyTokens.fontSize2,
              color: scheme.onSurface.withValues(alpha: .7),
            ),
          ),
          if (note != null) ...[
            const SizedBox(height: SpacingTokens.space4),
            Text(
              note!,
              style: TextStyle(
                fontSize: TypographyTokens.fontSize1,
                color: scheme.onSurface.withValues(alpha: .45),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpacingTokens.space8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: scheme.onSurface.withValues(alpha: .6)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _Failed({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SpacingTokens.space32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: SpacingTokens.space16),
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
