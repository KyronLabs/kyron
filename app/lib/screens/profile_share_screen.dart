// lib/screens/profile_share_screen.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:kyron_design_system/kyron_design_system.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../models/profile_model.dart';
import '../providers/current_user_provider.dart';
import '../services/kyron_links.dart';
import '../utils/api_error_message.dart';
import '../widgets/account_avatar.dart';
import '../widgets/app_logo.dart';
import '../widgets/hairline.dart';
import '../widgets/kyron_app_bar.dart';
import '../widgets/toast.dart';
import '../widgets/verified_badge.dart';

/// Your profile, as a card somebody else can take.
///
/// The cover and the avatar at the top are the same two pictures the profile
/// screen leads with; the QR code carries the same address the Share button
/// has always handed out, so a phone pointed at it lands in the app at this
/// account. Share and copy hand the link to somebody; Download paints the
/// whole card into the gallery.
class ProfileShareScreen extends ConsumerStatefulWidget {
  const ProfileShareScreen({super.key});

  @override
  ConsumerState<ProfileShareScreen> createState() => _ProfileShareScreenState();
}

class _ProfileShareScreenState extends ConsumerState<ProfileShareScreen> {
  /// What Download writes: the card as it is laid out, captured off the
  /// screen rather than re-drawn, so the saved picture is the picture shown.
  final GlobalKey _cardKey = GlobalKey();

  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: KyronAppBar(
        title: Text(
          AppLocalizations.of(context).ui('ui_profile_share', 'Share profile'),
        ),
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _Failed(
          message: describeApiError(e, sessionIsLive: true),
          onRetry: () => ref.read(currentUserProvider.notifier).refresh(),
        ),
        data: (user) {
          final profile = ProfileModel.fromCurrentUser(user);
          return _Loaded(
            profile: profile,
            cardKey: _cardKey,
            saving: _saving,
            onShare: () async {
              // The hand-off is felt once; the sheet the OS draws next does
              // the rest.
              HapticFeedback.lightImpact();
              await Share.share(
                _link(profile),
                subject: '${profile.displayName} on Kyron',
              );
            },
            onCopy: () async {
              HapticFeedback.selectionClick();
              await Clipboard.setData(ClipboardData(text: _link(profile)));
              if (!mounted) return;
              Toast.show(
                context,
                AppLocalizations.of(context)
                    .ui('ui_profile_share_copied', 'Link copied'),
                spot: ToastSpot.middle,
                icon: Iconsax.tick_circle_copy,
              );
            },
            onDownload: () => _download(context),
          );
        },
      ),
    );
  }

  String _link(ProfileModel profile) => KyronLinks.profile(
        handle: profile.username?.trim(),
        id: profile.id,
      );

  Future<void> _download(BuildContext context) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;

    setState(() => _saving = true);
    File? file;
    try {
      if (!await Gal.hasAccess() && !await Gal.requestAccess()) {
        HapticFeedback.warningNotification();
        Toast.show(
          context,
          l10n.ui(
            'ui_media_save_denied',
            'Allow Kyron to add to your photos to save this.',
          ),
          spot: ToastSpot.middle,
          icon: Iconsax.gallery_slash_copy,
        );
        return;
      }
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null || !mounted) return;

      // Through a file rather than bytes: the gallery keeps the PNG exactly
      // as it was painted, and a temp copy is what the media viewer's saver
      // writes too.
      file = File(
        '${Directory.systemTemp.path}/kyron-profile-'
        '${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await Gal.putImage(file.path);
      if (!mounted) return;
      HapticFeedback.successNotification();
      Toast.show(
        context,
        l10n.ui('ui_media_saved', 'Saved to your photos'),
        spot: ToastSpot.middle,
        icon: Iconsax.tick_circle_copy,
      );
    } catch (_) {
      if (!mounted) return;
      HapticFeedback.errorNotification();
      Toast.show(
        context,
        l10n.ui('ui_media_save_failed', 'Could not save it. Try again.'),
        spot: ToastSpot.middle,
        icon: Iconsax.warning_2_copy,
      );
    } finally {
      setState(() => _saving = false);
      final written = file;
      if (written != null) {
        written.delete().then((_) {}, onError: (_) {});
      }
    }
  }
}

class _Loaded extends StatelessWidget {
  final ProfileModel profile;
  final GlobalKey cardKey;
  final bool saving;
  final VoidCallback onShare;
  final VoidCallback onCopy;
  final VoidCallback onDownload;

  const _Loaded({
    required this.profile,
    required this.cardKey,
    required this.saving,
    required this.onShare,
    required this.onCopy,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(SpacingTokens.space20),
      children: [
        RepaintBoundary(
          key: cardKey,
          child: _Card(profile: profile),
        ),
        const SizedBox(height: SpacingTokens.space20),
        Row(
          children: [
            Expanded(
              child: _Action(
                icon: Iconsax.send_2_copy,
                label: l10n.ui('ui_profile_share_link', 'Share link'),
                onTap: onShare,
              ),
            ),
            const SizedBox(width: SpacingTokens.space12),
            Expanded(
              child: _Action(
                icon: Iconsax.link_copy,
                label: l10n.ui('ui_profile_share_copy', 'Copy link'),
                onTap: onCopy,
              ),
            ),
            const SizedBox(width: SpacingTokens.space12),
            Expanded(
              child: _Action(
                icon: Iconsax.document_download_copy,
                label: l10n.ui('ui_profile_share_download', 'Download'),
                onTap: saving ? null : onDownload,
              ),
            ),
          ],
        ),
        const SizedBox(height: SpacingTokens.space8),
        Text(
          l10n.ui(
            'ui_profile_share_download_hint',
            'The download saves this card as a picture.',
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: TypographyTokens.fontSize1,
            color: scheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

/// The card itself: everything Download writes into the gallery.
class _Card extends StatelessWidget {
  final ProfileModel profile;

  const _Card({required this.profile});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final link = KyronLinks.profile(
      handle: profile.username?.trim(),
      id: profile.id,
    );

    final joined = profile.createdAt;
    final joinedLine = joined == null
        ? null
        : l10n
            .ui('ui_profile_joined', r'Joined $date')
            .replaceAll(r'$date', DateFormat.yMMMM(locale).format(joined));
    final member = profile.memberNumber;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(RadiusTokens.radius20),
        border: Border.all(
          color: RuleLine.colourOf(scheme),
          width: RuleLine.weight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The cover, then the avatar straddling its lower edge -- the same
          // arrangement the profile screen leads with.
          SizedBox(
            height: 120,
            child: profile.coverUrl != null
                ? Image.network(
                    profile.coverUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _CoverFallback(scheme),
                  )
                : _CoverFallback(scheme),
          ),
          Transform.translate(
            offset: const Offset(0, -28),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: SpacingTokens.space16),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surface,
                  ),
                  child: AccountAvatar(radius: 28),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const AppLogo(size: 28),
                    if (profile.verified)
                      VerifiedBadge(
                        size: VerifiedBadge.sizeFor(
                          TypographyTokens.fontSize4,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: SpacingTokens.space12),
                Text(
                  profile.displayName,
                  style: TextStyle(
                    fontSize: TypographyTokens.fontSize5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                if ((profile.username?.trim() ?? '').isNotEmpty)
                  Text(
                    '@${profile.username!.trim()}',
                    style: TextStyle(
                      fontSize: TypographyTokens.fontSize2,
                      color: scheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                if (joinedLine != null || member != null) ...[
                  const SizedBox(height: SpacingTokens.space4),
                  Text(
                    [
                      if (member != null)
                        l10n
                            .ui('ui_profile_member_no', r'Member no. $no')
                            .replaceAll(r'$no', '$member'),
                      if (joinedLine != null) joinedLine,
                    ].join('  ·  '),
                    style: TextStyle(
                      fontSize: TypographyTokens.fontSize1,
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
                // Broken, not solid: the card is one thing -- a member, a
                // number, an address -- and this line divides it rather than
                // ending anything. The same line the profile screen's tabs
                // sit under.
                const Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: SpacingTokens.space12),
                  child: BrokenRuleLine(),
                ),
                // Black on white, always: a QR drawn in the theme's colours
                // inverts in the dark theme, and scanners read dark modules
                // on a light ground far more reliably than the reverse.
                Container(
                  padding: const EdgeInsets.all(SpacingTokens.space16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(
                      Radius.circular(RadiusTokens.radius12),
                    ),
                  ),
                  child: QrImageView(
                    data: link,
                    size: 180,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Colors.black,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverFallback extends StatelessWidget {
  final ColorScheme scheme;

  const _CoverFallback(this.scheme);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: scheme.primary.withValues(alpha: 0.12),
      child: const Center(child: AppLogo.silhouette(size: 40)),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(KyronTheme.buttonHeight),
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RadiusTokens.radiusFull),
        ),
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
