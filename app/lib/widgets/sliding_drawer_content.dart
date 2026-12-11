import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import '../models/current_user.dart';
import '../providers/current_user_provider.dart';
import '../routes.dart';
import '../screens/profile_screen.dart' show FollowListArgs;
import 'verified_badge.dart';
import 'view_once.dart' show SwirlingSpeckles;
import '../services/app_info.dart';

import '../utils/format_count.dart';
import '../config/legal_links.dart';
import '../services/app_browser.dart';

import 'skeleton.dart';
import 'app_sheet.dart';

class SlidingDrawerContent extends ConsumerWidget {
  final VoidCallback onCloseDrawer;

  /// Switches the app shell to one of its bottom-nav tabs.
  ///
  /// Communities is a tab, not a route: pushing '/communities' matched nothing
  /// and opened the splash screen. The drawer asks the shell to switch instead.
  final void Function(int index)? onSelectTab;

  /// The bottom-nav index Communities sits at, kept beside the shell that
  /// defines it.
  static const communitiesTab = 3;

  const SlidingDrawerContent({
    super.key,
    required this.onCloseDrawer,
    this.onSelectTab,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final userAsync = ref.watch(currentUserProvider);

    return Material(
      color: scheme.surface,
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height:
                  MediaQuery.of(context).padding.top + SpacingTokens.space16,
            ),
            userAsync.when(
              loading: () => _headerSkeleton(),
              error: (_, __) => _RetryProfile(child: _headerSkeleton()),
              data: (user) => _header(context, scheme, user),
            ),
            const SizedBox(height: SpacingTokens.space16),
            _sectionDivider(scheme),
            // Expanded, with no Spacer under it. Both were flexible before, so
            // the list and the gap below it split the leftover space evenly
            // and the last item was cut off halfway down.
            Expanded(child: _navigation(context, userAsync.value)),
            _footer(context, scheme),
            SizedBox(
              height:
                  MediaQuery.of(context).padding.bottom + SpacingTokens.space8,
            ),
          ],
        ),
      ),
    );
  }

  // ============= HEADER SECTION =============

  Widget _header(BuildContext context, ColorScheme scheme, CurrentUser user) {
    final handle = user.handle;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.space20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _go(context, Routes.profile),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scheme.primary, width: 2),
              ),
              child: ClipOval(
                child: CircleAvatar(
                  backgroundColor: scheme.tertiaryContainer,
                  foregroundImage: user.avatarUrl == null
                      ? null
                      : NetworkImage(user.avatarUrl!),
                  child: Icon(
                    Iconsax.user_copy,
                    size: 24,
                    color: scheme.onTertiaryContainer,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: SpacingTokens.space12),
          NameWithBadge(
            name: user.displayName,
            verified: user.verified,
            style: TextStyle(
              fontSize: TypographyTokens.fontSize4,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          if (handle != null)
            Text(
              handle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: TypographyTokens.fontSize2,
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          const SizedBox(height: SpacingTokens.space8),

          // Followers and following. Both arrive in the same /profile/me
          // response the avatar above comes from; the client used to read the
          // follower count and drop the other.
          //
          // Each opens its list -- the same pages the profile's counts open.
          // A count that cannot be pressed reads as a button that is broken.
          Row(
            children: [
              _stat(
                context,
                user.followers,
                AppLocalizations.of(context).followers,
                key: const ValueKey('drawer-followers'),
                onTap: () => _follows(context, user, followers: true),
              ),
              const SizedBox(width: SpacingTokens.space16),
              _stat(
                context,
                user.following,
                AppLocalizations.of(context).following,
                key: const ValueKey('drawer-following'),
                onTap: () => _follows(context, user, followers: false),
              ),
            ],
          ),

          if (user.did != null) ...[
            const SizedBox(height: SpacingTokens.space8),
            GestureDetector(
              onTap: () => _showDIDModal(context, user.did!),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SpacingTokens.space8,
                  vertical: SpacingTokens.space4,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(RadiusTokens.radius8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.document_copy,
                      size: 12,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: SpacingTokens.space4),
                    Text(
                      _truncateDID(user.did!),
                      style: TextStyle(
                        fontSize: TypographyTokens.fontSize1,
                        color: scheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The people following [user], or those they follow: closes the drawer
  /// first, as every other item here does.
  void _follows(BuildContext context, CurrentUser user,
      {required bool followers}) {
    onCloseDrawer();
    Navigator.pushNamed(
      context,
      followers ? Routes.followers : Routes.following,
      arguments: FollowListArgs(
        userId: user.id,
        title: user.displayName,
        followers: followers,
      ),
    );
  }

  Widget _stat(
    BuildContext context,
    int value,
    String label, {
    Key? key,
    VoidCallback? onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatCount(value),
          style: TextStyle(
            fontSize: TypographyTokens.fontSize3,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(width: SpacingTokens.space4),
        Text(
          label,
          style: TextStyle(
            fontSize: TypographyTokens.fontSize2,
            color: scheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // Taller than the words, so a thumb need not land on them exactly.
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SpacingTokens.space4),
          child: row,
        ),
      ),
    );
  }

  /// The header's own shape while /profile/me is in flight.
  ///
  /// It used to be three still grey blocks and it stopped at the handle, so
  /// the counts below it popped in and shoved the navigation down. These are
  /// the real widget's sizes, shimmering, down to the followers row.
  Widget _headerSkeleton() {
    return const SkeletonGroup(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: SpacingTokens.space20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox.circle(size: 56),
            SizedBox(height: SpacingTokens.space12),
            // The display name, at the height its text occupies.
            SkeletonBox.line(width: 150, height: 17),
            SizedBox(height: SpacingTokens.space8),
            // The handle.
            SkeletonBox.line(width: 96, height: 13),
            SizedBox(height: SpacingTokens.space12),
            // Followers, following, KP -- the row that was missing entirely.
            Row(
              children: [
                SkeletonBox.line(width: 72, height: 15),
                SizedBox(width: SpacingTokens.space16),
                SkeletonBox.line(width: 70, height: 15),
                SizedBox(width: SpacingTokens.space16),
                SkeletonBox.line(width: 44, height: 15),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _truncateDID(String did) =>
      did.length <= 15 ? did : '${did.substring(0, 15)}…';

  // ============= NAVIGATION SECTION =============

  Widget _sectionDivider(ColorScheme scheme) => Divider(
        height: 1,
        thickness: 1,
        color: scheme.onSurface.withValues(alpha: 0.1),
      );

  Widget _navigation(BuildContext context, CurrentUser? user) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: SpacingTokens.space12),
      // Scrollable rather than shrink-wrapped: on a short screen, or at a
      // large text size, the items no longer have to fit to be reachable.
      children: [
        _pillButton(
          context,
          icon: Iconsax.people_copy,
          label: l10n.communities,
          onTap: () {
            onCloseDrawer();
            onSelectTab?.call(communitiesTab);
          },
        ),
        // Two lists of posts you kept, so one row: the word "posts" is what
        // made them too long to share it.
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SpacingTokens.space12,
          ),
          child: Row(
            children: [
              Expanded(
                child: _pillButton(
                  context,
                  key: const ValueKey('drawer-saved'),
                  icon: Iconsax.archive_add_copy,
                  label: l10n.ui('ui_drawer_saved', 'Saved'),
                  inset: false,
                  onTap: () => _go(context, Routes.savedPosts),
                ),
              ),
              const SizedBox(width: SpacingTokens.space8),
              Expanded(
                child: _pillButton(
                  context,
                  key: const ValueKey('drawer-liked'),
                  icon: Iconsax.heart_copy,
                  label: l10n.ui('ui_drawer_liked', 'Liked'),
                  inset: false,
                  onTap: () => _go(context, Routes.likedPosts),
                ),
              ),
            ],
          ),
        ),
        _pillButton(
          context,
          icon: Iconsax.setting_copy,
          label: l10n.settings,
          onTap: () => _go(context, Routes.settings),
        ),
        _pillButton(
          context,
          icon: Iconsax.info_circle_copy,
          label: l10n.helpAndSupport,
          onTap: () => _go(context, Routes.help),
        ),
        // The way to the badge, for an account without it, after everything
        // somebody opens the menu to reach. An account that has it is told
        // so by the badge beside its name; a card saying so too was noise.
        // Hidden until the account is known, so it never flashes at
        // somebody who is verified.
        if (user != null && !user.verified)
          Padding(
            // The pills' own margin, so its edges line up with theirs.
            padding: const EdgeInsets.fromLTRB(
              SpacingTokens.space12,
              SpacingTokens.space12,
              SpacingTokens.space12,
              SpacingTokens.space4,
            ),
            child: Material(
              key: const ValueKey('drawer-verification'),
              borderRadius: BorderRadius.circular(RadiusTokens.radius16),
              clipBehavior: Clip.antiAlias,
              child: Ink(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      KyronTheme.darkBackground,
                      KyronTheme.darkBackground,
                      Color(0xFFFF0000)
                    ],
                    stops: [0, .58, 1],
                  ),
                ),
                child: InkWell(
                  onTap: () => _go(context, Routes.verification),
                  child: Stack(alignment: Alignment.center, children: [
                    const PositionedDirectional(
                        top: 0,
                        bottom: 0,
                        end: 0,
                        width: 100,
                        child: SwirlingSpeckles(
                            seed: 'verification', loop: false)),
                    Padding(
                      padding: const EdgeInsets.all(SpacingTokens.space16),
                      child: Row(children: [
                        const ExcludeSemantics(
                            child: VerifiedBadge(
                                size: 24, color: KyronTheme.primary500)),
                        const SizedBox(width: SpacingTokens.space12),
                        Expanded(
                            child: Text(
                                l10n.ui(
                                    'ui_verify_hero', 'Get verified on Kyron'),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700))),
                        const Icon(Iconsax.arrow_right_3_copy,
                            color: Colors.white, size: 20),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// One item of the menu. [inset] is false for a pill sharing a row, whose
  /// row already carries the menu's side margin.
  Widget _pillButton(
    BuildContext context, {
    Key? key,
    required IconData icon,
    required String label,
    String? badge,
    bool inset = true,
    VoidCallback? onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      key: key,
      padding: EdgeInsets.symmetric(
        horizontal: inset ? SpacingTokens.space12 : 0,
        vertical: SpacingTokens.space4,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(RadiusTokens.radiusMd),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(
              horizontal: SpacingTokens.space16,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(RadiusTokens.radiusMd),
              border: Border.all(
                color: scheme.onSurface.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: scheme.onSurface.withValues(alpha: 0.8),
                ),
                const SizedBox(width: SpacingTokens.space12),
                Expanded(
                  // One line, shrunk rather than wrapped: half a menu's width
                  // holds "Saved" easily and "Zilizohifadhiwa" only smaller,
                  // and a second line would not fit the pill.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: TypographyTokens.fontSize3,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SpacingTokens.space8,
                      vertical: SpacingTokens.space4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.secondary,
                      borderRadius: BorderRadius.circular(RadiusTokens.radius8),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: TypographyTokens.fontSize1,
                        color: scheme.onSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============= FOOTER SECTION =============

  Widget _footer(BuildContext context, ColorScheme scheme) {
    return Padding(
      padding: EdgeInsets.only(
        left: SpacingTokens.space20,
        right: SpacingTokens.space20,
        bottom: MediaQuery.of(context).padding.bottom + SpacingTokens.space20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _textLink(
                context,
                AppLocalizations.of(context).ui('ui_terms', 'Terms'),
                onTap: () =>
                    _leave(context, LegalLinks.terms, LegalLinks.termsTitle),
              ),
              const SizedBox(width: SpacingTokens.space16),
              Text(
                '•',
                style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.3),
                  fontSize: TypographyTokens.fontSize0,
                ),
              ),
              const SizedBox(width: SpacingTokens.space16),
              _textLink(
                context,
                AppLocalizations.of(context).ui('ui_privacy', 'Privacy'),
                onTap: () => _leave(
                  context,
                  LegalLinks.privacy,
                  LegalLinks.privacyTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: SpacingTokens.space12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _chipButton(
                context,
                AppLocalizations.of(context).ui('ui_help', 'Help'),
                Iconsax.info_circle_copy,
                onTap: () => _go(context, Routes.help),
              ),
              const SizedBox(width: SpacingTokens.space12),
              _chipButton(
                context,
                AppLocalizations.of(context).ui('ui_feedback', 'Feedback'),
                Iconsax.message_edit_copy,
                onTap: () => _go(context, Routes.settingsFeedback),
              ),
            ],
          ),
          const SizedBox(height: SpacingTokens.space16),

          // The running build, read from the bundle. This line was the literal
          // string "Kyron v1.0.0", so it said 1.0.0 on every build ever
          // shipped.
          FutureBuilder<AppInfo>(
            future: AppInfo.load(),
            builder: (context, snapshot) {
              final version = snapshot.data?.display;
              return GestureDetector(
                onTap: () => _go(context, Routes.about),
                child: Text(
                  version == null ? 'Kyron' : 'Kyron $version',
                  style: TextStyle(
                    fontSize: TypographyTokens.fontSize0,
                    color: scheme.onSurface.withValues(alpha: 0.4),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _textLink(BuildContext context, String label, {VoidCallback? onTap}) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: TypographyTokens.fontSize1,
          color: scheme.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _chipButton(
    BuildContext context,
    String label,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RadiusTokens.radius8),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SpacingTokens.space12,
            vertical: SpacingTokens.space8,
          ),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: isDark ? 0.1 : 0.08),
            borderRadius: BorderRadius.circular(RadiusTokens.radius8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12, color: scheme.primary),
              const SizedBox(width: SpacingTokens.space4),
              Text(
                label,
                style: TextStyle(
                  fontSize: TypographyTokens.fontSize1,
                  color: scheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Closes the drawer, then navigates. Doing it in this order stops the
  /// drawer sliding shut behind the screen that just opened.
  void _go(BuildContext context, String route) {
    onCloseDrawer();
    Navigator.pushNamed(context, route);
  }

  /// The same, for a published page. Same order, same reason.
  void _leave(BuildContext context, String url, String title) {
    onCloseDrawer();
    AppBrowser.open(context, url, title: title);
  }

  // ============= DID MODAL =============

  void _showDIDModal(BuildContext context, String did) {
    final scheme = Theme.of(context).colorScheme;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(RadiusTokens.radius20),
        ),
      ),
      builder: (sheetContext) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SpacingTokens.space24,
              0,
              SpacingTokens.space24,
              SpacingTokens.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetHandle(),
                const SizedBox(height: SpacingTokens.space4),
                Text(
                  AppLocalizations.of(context)
                      .ui('ui_decentralized_id', 'Decentralized ID'),
                  style: TextStyle(
                    fontSize: TypographyTokens.fontSize5,
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: SpacingTokens.space16),
                Container(
                  padding: const EdgeInsets.all(SpacingTokens.space16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(RadiusTokens.radiusMd),
                    border: Border.all(
                      color: scheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: SelectableText(
                    did,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: TypographyTokens.fontSize2,
                      fontFamily: 'monospace',
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: SpacingTokens.space20),
                FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: did));
                    if (!sheetContext.mounted) return;
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(sheetContext).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context).didCopied),
                      ),
                    );
                  },
                  icon: const Icon(Iconsax.copy_copy, size: 18),
                  label: Text(AppLocalizations.of(context).copy),
                  // The theme's 40, as the login button is: no button is 48.
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(KyronTheme.buttonHeight),
                  ),
                ),
              ],
            ),
          )),
    );
  }
}

/// Only the failed profile header owns the retry. Removing it cancels the timer.
class _RetryProfile extends ConsumerStatefulWidget {
  const _RetryProfile({required this.child});
  final Widget child;

  @override
  ConsumerState<_RetryProfile> createState() => _RetryProfileState();
}

class _RetryProfileState extends ConsumerState<_RetryProfile> {
  Timer? _timer;
  int _seconds = 2;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  void _schedule() {
    _timer = Timer(Duration(seconds: _seconds), () async {
      if (!ref.read(currentUserProvider).hasError) return;
      await ref.read(currentUserProvider.notifier).load(force: true);
      if (mounted && ref.read(currentUserProvider).hasError) {
        _seconds = (_seconds * 2).clamp(2, 30);
        _schedule();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
