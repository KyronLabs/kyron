import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../models/feed_post.dart';
import '../services/kyron_links.dart';
import '../models/moderation_case.dart';
import '../providers/current_user_provider.dart';
import '../providers/feed_provider.dart';
import '../providers/moderation_provider.dart';
import '../repositories/moderation_repository.dart';
import '../routes.dart';
import '../screens/second_factor_screen.dart';
import '../screens/moderation_screens.dart';
import '../screens/report_screen.dart';
import '../screens/translation_sheet.dart';
import '../services/app_log.dart';

import 'interaction_settings_sheet.dart';
import 'toast.dart';

import '../l10n/app_localizations.dart';
import 'app_sheet.dart';
import 'edit_post_sheet.dart';
import '../providers/post_detail_provider.dart' show postDetailProvider;

/// The menu behind a post's overflow button.
///
/// Everything here does something. A menu of options that quietly do nothing
/// is worse than a shorter menu, so an entry only appears once the thing it
/// claims to do is wired up.
class PostOptionsSheet {
  const PostOptionsSheet._();

  static Future<void> show(
    BuildContext context,
    WidgetRef ref, {
    required FeedPost post,
    required PostListSource source,
  }) {
    HapticFeedback.lightImpact();
    return showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _Options(post: post, source: source),
    );
  }
}

class _Options extends ConsumerStatefulWidget {
  final FeedPost post;
  final PostListSource source;

  const _Options({required this.post, required this.source});

  @override
  ConsumerState<_Options> createState() => _OptionsState();
}

class _OptionsState extends ConsumerState<_Options> {
  bool _busy = false;

  FeedPost get _post => widget.post;

  ModerationRepository get _moderation =>
      ref.read(moderationRepositoryProvider);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final me = ref.watch(currentUserProvider).asData?.value;
    final mine = me != null && me.id == _post.author.id;
    final author = _post.author.displayName;
    // Held here rather than read through `ref` later: an Undo is tapped on
    // the toast after this sheet has closed, and a closed sheet's `ref` is
    // gone with it.
    final moderation = _moderation;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Item(
              icon: Iconsax.language_square_copy,
              label: AppLocalizations.of(context).literaltranslatePost,
              onTap: () => _replace(
                () => TranslationSheet.show(context, _post.content, _post.id),
              ),
            ),
            _Item(
              icon: Iconsax.copy_copy,
              label: AppLocalizations.of(context).literalcopyPostText,
              onTap: () => _run(
                () async {
                  await Clipboard.setData(ClipboardData(text: _post.content));
                },
                AppLocalizations.of(context)
                    .ui('ui_post_text_copied', 'Post text copied'),
              ),
            ),
            _Item(
              icon: Iconsax.link_copy,
              label: AppLocalizations.of(context).literalcopyLinkToPost,
              onTap: () => _run(
                () async {
                  await Clipboard.setData(
                    ClipboardData(text: KyronLinks.post(_post.id)),
                  );
                },
                AppLocalizations.of(context)
                    .ui('ui_link_copied', 'Link copied'),
              ),
            ),

            _divider(scheme),

            // Feed control. These change what you are shown, and each takes
            // effect on the server rather than only in this session.
            _Item(
              icon: Iconsax.like_1_copy,
              label: AppLocalizations.of(context).literalshowMorePostsLikeThis,
              onTap: () => _run(
                () => _moderation.setInterest(_post.id, more: true),
                AppLocalizations.of(context).ui(
                  'ui_interest_noted',
                  'Noted. This helps shape what you are shown.',
                ),
                undo: () => moderation.clearInterest(_post.id),
              ),
            ),
            _Item(
              icon: Iconsax.dislike_copy,
              label: AppLocalizations.of(context).literalnotInterestedInThis,
              subtitle: AppLocalizations.of(context)
                  .literalhidesItAndTellsUsToShowFewerLikeIt,
              onTap: () => _run(
                () => _moderation.setInterest(_post.id, more: false),
                AppLocalizations.of(context).ui(
                  'ui_posts_hidden',
                  'Hidden. We will show you fewer like it.',
                ),
                removesPost: true,
                // Taking it back brings the post back too: the server
                // unhides what this tap hid.
                undo: () => moderation.clearInterest(_post.id),
              ),
            ),
            _Item(
              icon: Iconsax.eye_slash_copy,
              label: AppLocalizations.of(context).literalhideThisPost,
              onTap: () => _run(
                () => _moderation.setHidden(_post.id, true),
                AppLocalizations.of(context)
                    .ui('ui_post_hidden', 'Post hidden'),
                removesPost: true,
              ),
            ),
            _Item(
              icon: Iconsax.notification_bing_copy,
              label: AppLocalizations.of(context).literalmuteThisThread,
              subtitle: AppLocalizations.of(context)
                  .literalstopSeeingThisPostAndRepliesToIt,
              onTap: () => _run(
                () => _moderation.setThreadMuted(_post.id, true),
                AppLocalizations.of(context)
                    .ui('ui_thread_muted', 'Thread muted'),
                removesPost: true,
              ),
            ),
            _Item(
              icon: Iconsax.text_block_copy,
              label: AppLocalizations.of(context).literalmuteWordsOrTags,
              onTap: () => _replace(
                () => Navigator.pushNamed(context, '/settings/muted-words'),
              ),
            ),

            // Your own post. These were missing entirely, so the only menu a
            // post's author saw was the feed-control half -- no way to see how
            // it was doing, and no way to delete it.
            if (mine) ...[
              _divider(scheme),
              // Only while the window is open: an item that then says "too
              // late" is a door painted on a wall.
              if (_post.canEditAt(DateTime.now()))
                _Item(
                  key: const ValueKey('post-option-edit'),
                  icon: Iconsax.edit_2_copy,
                  label: AppLocalizations.of(context)
                      .ui('ui_edit_post', 'Edit post'),
                  subtitle: AppLocalizations.of(context).ui(
                    'ui_edit_post_detail',
                    'For 15 minutes after posting',
                  ),
                  onTap: _edit,
                ),
              _Item(
                icon: Iconsax.chart_2_copy,
                label: AppLocalizations.of(context).postAnalytics,
                subtitle: AppLocalizations.of(context)
                    .literalviewersLikesSavesAndComments,
                onTap: () => _replace(
                  () => Navigator.pushNamed(
                    context,
                    Routes.postAnalytics,
                    arguments: _post.id,
                  ),
                ),
              ),
              _Item(
                icon: Iconsax.global_copy,
                label: AppLocalizations.of(context).literalwhoCanReply,
                subtitle: _post.replyPolicy.label,
                onTap: _changeReplyPolicy,
              ),
              _Item(
                icon: Iconsax.trash_copy,
                label: AppLocalizations.of(context).literaldeletePost,
                destructive: true,
                onTap: _confirmDelete,
              ),
            ],

            if (!mine) ...[
              _divider(scheme),
              _Item(
                icon: Iconsax.volume_slash_copy,
                label: AppLocalizations.of(context).literalmuteAuthor(author),
                subtitle: AppLocalizations.of(context).ui(
                  'ui_mute_detail',
                  'You will stop seeing their posts. They are not told.',
                ),
                onTap: () => _run(
                  () => _moderation.setUserMuted(_post.author.id, true),
                  AppLocalizations.of(context).authorPostsHidden(author),
                  removesPost: true,
                ),
              ),
              _Item(
                icon: Iconsax.profile_delete_copy,
                label: AppLocalizations.of(context).literalblockAuthor(author),
                subtitle: AppLocalizations.of(context).ui(
                  'ui_block_detail',
                  'Neither of you will see the other, or be able to follow.',
                ),
                destructive: true,
                onTap: _confirmBlock,
              ),
              _Item(
                icon: Iconsax.flag_copy,
                label: AppLocalizations.of(context).literalreportPost,
                destructive: true,
                onTap: () => _replace(
                  () => ReportScreen.open(
                    context,
                    target: ReportTarget.post,
                    targetId: _post.id,
                    subject: AppLocalizations.of(context)
                        .ui('ui_this_post', 'this post'),
                  ),
                ),
              ),
              _Item(
                icon: Iconsax.user_remove_copy,
                label: AppLocalizations.of(context).literalreportAuthor(author),
                destructive: true,
                onTap: () => _replace(
                  () => ReportScreen.open(
                    context,
                    target: ReportTarget.user,
                    targetId: _post.author.id,
                    subject: author,
                  ),
                ),
              ),
              // The team can decide about a post where they find it, not only
              // once somebody has reported it.
              if (me?.isStaff ?? false)
                _Item(
                  icon: Iconsax.judge_copy,
                  label: 'Decide about this post',
                  subtitle: 'Moderation: remove it, warn, suspend or ban',
                  onTap: () async {
                    // Before the sheet closes: the code sheet needs a live
                    // context to open from.
                    if (!await passStaffSecondFactor(context)) return;
                    if (!context.mounted) return;
                    await _replace(
                      () => Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => DecisionScreen(
                            subject: CaseAccount(
                              id: _post.author.id,
                              name: _post.author.name,
                              username: _post.author.username,
                              avatarUrl: _post.author.avatarUrl,
                            ),
                            target: ReportTarget.post,
                            targetId: _post.id,
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],

            const SizedBox(height: SpacingTokens.space16),
          ],
        ),
      ),
    );
  }

  Widget _divider(ColorScheme scheme) => Divider(
        height: SpacingTokens.space16,
        thickness: 0.5,
        color: scheme.outline.withValues(alpha: 0.2),
      );

  /// Closes the sheet, then opens something else. Done in this order so the
  /// sheet is not still animating shut underneath the next screen.
  /// Closes this menu and opens the editor, and puts the post it comes back
  /// with wherever it is shown: this list, and its own page if that is open.
  ///
  /// What is needed afterwards is taken before the menu goes, because by the
  /// time the editor answers this sheet's own context and ref are gone.
  Future<void> _edit() async {
    final host = Navigator.of(context).context;
    final container = ProviderScope.containerOf(context);
    final source = widget.source;
    final overlay = Toast.anchor(context);
    final done = AppLocalizations.of(context).ui('ui_post_edited', 'Edited');
    Navigator.pop(context);

    final updated = await EditPostSheet.show(host, _post);
    if (updated == null) return;
    container.read(postListProvider(source).notifier).replace(updated);
    final page = postDetailProvider(updated.id);
    if (container.exists(page)) {
      container.read(page.notifier).replacePost(updated);
    }
    Toast.showOn(overlay, done);
  }

  Future<void> _replace(Future<void> Function() open) async {
    Navigator.pop(context);
    await open();
  }

  /// Runs an action, closes the sheet, and says what happened.
  ///
  /// [removesPost] drops it from the list straight away: an action whose whole
  /// point is "stop showing me this" that leaves it on screen has not visibly
  /// done anything.
  ///
  /// [undo], when given, puts an Undo on the toast that runs it and puts the
  /// post back where it was. "Not interested" used to have none, and nowhere
  /// else to take it back either: a slip of the thumb stayed in the ranking.
  Future<void> _run(
    Future<void> Function() action,
    String done, {
    bool removesPost = false,
    Future<void> Function()? undo,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);

    // Captured before the pop: this sheet is gone by the time it has
    // something to say about what it did.
    final overlay = Toast.anchor(context);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context);
    final list = ref.read(postListProvider(widget.source).notifier);
    final post = _post;
    final at = ref
        .read(postListProvider(widget.source))
        .posts
        .indexWhere((p) => p.id == post.id);
    try {
      await action();
      if (removesPost) list.remove(post.id);
      navigator.pop();
      Toast.showOn(
        overlay,
        done,
        action: undo == null
            ? null
            : ToastAction(l10n.ui('ui_undo', 'Undo'), () async {
                try {
                  await undo();
                  if (removesPost && at >= 0) list.restore(post, at);
                } catch (e) {
                  AppLog.instance.error('moderation', 'Undo failed: $e');
                  Toast.showOn(
                      overlay, l10n.literalthatDidNotGoThroughTryAgain);
                }
              }),
      );
    } catch (e) {
      AppLog.instance.error('moderation', 'Action failed: $e');
      navigator.pop();
      Toast.showOn(overlay, l10n.literalthatDidNotGoThroughTryAgain);
    }
  }

  /// Changing the reply setting after the fact. The composer offers it before
  /// posting; a post that turns out to need it later had no way to get it.
  Future<void> _changeReplyPolicy() async {
    final chosen = await InteractionSettingsSheet.show(
      context,
      _post.replyPolicy,
    );
    if (chosen == null || !mounted) return;

    await _run(
      () => ref.read(feedRepositoryProvider).setReplyPolicy(_post.id, chosen),
      AppLocalizations.of(context).repliesPolicy(chosen.label.toLowerCase()),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context).deleteThisPost),
        content: Text(
          AppLocalizations.of(context).ui(
            'ui_post_delete_detail',
            'It is removed from your profile and from everyone else\'s feed. Replies to it go with it.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(AppLocalizations.of(context).delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await _run(
      () => ref.read(feedRepositoryProvider).delete(_post.id),
      AppLocalizations.of(context).ui('ui_post_deleted', 'Post deleted'),
      removesPost: true,
    );
  }

  Future<void> _confirmBlock() async {
    final author = _post.author.displayName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context).literalblockAuthor2(author)),
        content: Text(
          AppLocalizations.of(context).ui(
            'ui_block_detail',
            'Neither of you will see the other on Kyron, and any follow between you is removed. They are not told.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(AppLocalizations.of(context).block),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await _run(
      () => _moderation.setBlocked(_post.author.id, true),
      AppLocalizations.of(context).authorBlocked(author),
      removesPost: true,
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final bool destructive;
  final VoidCallback onTap;

  const _Item({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    this.destructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = destructive ? scheme.error : scheme.onSurface;

    return ListTile(
      leading: Icon(icon, size: 20, color: color),
      title: Text(
        label,
        style: TextStyle(color: color, fontSize: TypographyTokens.fontSize3),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: const TextStyle(fontSize: TypographyTokens.fontSize1),
            ),
      dense: true,
      onTap: onTap,
    );
  }
}
