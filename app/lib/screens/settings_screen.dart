import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../providers/auth_provider.dart';
import '../providers/identity_provider.dart';
import '../providers/current_user_provider.dart';
import '../models/app_theme.dart';
import '../providers/preferences_provider.dart';
import '../utils/api_error_message.dart';
import '../services/app_preferences.dart';
import '../widgets/action_sheet.dart';
import '../widgets/kyron_toggle.dart';
import '../routes.dart';
import 'second_factor_screen.dart';

import 'dart:async';

import '../widgets/kyron_app_bar.dart';

import '../config/supabase_config.dart';
import '../l10n/app_localizations.dart';
import '../utils/localized_settings.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// The signed-in account, read from the live Supabase session.
  ///
  /// These rows used to read "@alice" and "alice@kyron.so" -- hard-coded, so
  /// the settings screen showed the same person to everyone, and "Log Out"
  /// named an account nobody was signed in as.
  String get _email =>
      Supabase.instance.client.auth.currentUser?.email ??
      AppLocalizations.of(context)
          .ui('ui_settings_not_signed_in', 'Not signed in');

  String get _handle {
    final metadata =
        Supabase.instance.client.auth.currentUser?.userMetadata ?? const {};
    final username = (metadata['username'] as String?)?.trim();
    if (username != null && username.isNotEmpty) return '@$username';
    // No placeholder handle: "@user" for everyone is what made a real account
    // indistinguishable from filler elsewhere in the app.
    final email = Supabase.instance.client.auth.currentUser?.email;
    return email ??
        AppLocalizations.of(context)
            .ui('ui_settings_your_account', 'Your account');
  }

  bool _loggingOut = false;

  /// Enough of a DID to recognise, in the width a settings row allows.
  static String _shortDid(String did) =>
      did.length <= 24 ? did : '${did.substring(0, 21)}…';

  /// Offers the palettes and applies whichever is chosen.
  ///
  /// A sheet rather than a switch. A switch cannot say "whatever the phone is
  /// set to", which is what most people want and what the app did before this
  /// setting existed; and the design system defines three palettes, not two.
  Future<void> _chooseTheme() async {
    final current = ref.read(preferencesProvider).theme;
    final chosen = await ActionSheet.show<AppTheme>(
      context,
      title: AppLocalizations.of(context).ui('ui_appearance', 'Appearance'),
      actions: [
        for (final theme in AppTheme.values)
          SheetAction(
            value: theme,
            label: AppLocalizations.of(context).themeName(theme),
            detail: AppLocalizations.of(context).themeDetail(theme),
            selected: theme == current,
            icon: switch (theme) {
              AppTheme.system => Iconsax.mobile_copy,
              AppTheme.light => Iconsax.sun_1_copy,
              AppTheme.dark => Iconsax.moon_copy,
              AppTheme.dim => Iconsax.lamp_on_copy,
            },
          ),
      ],
    );
    if (chosen == null) return;
    await ref.read(preferencesProvider.notifier).setTheme(chosen);
  }

  void _showTooltip(String message) {
    // Long-press help tooltip (Progressive-Disclosure)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _groupHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 24, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: TypographyTokens.fontSize1,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _settingsRow({
    Key? key,
    required IconData icon,
    required String label,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    String? helpText,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      onLongPress: helpText != null ? () => _showTooltip(helpText) : null,
      // No horizontal drag handler here. There used to be one, announcing
      // "Reset <row> to default" in a snackbar and resetting nothing -- on
      // every row, including the ones that only navigate. It also swallowed
      // the swipe that pops the screen.
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        label: label,
        value: subtitle,
        // A floor, not a ceiling. This was a fixed `height: 56`, which is
        // enough for a label and a subtitle at one text size and not at
        // others -- the account row, whose subtitle is a whole email address,
        // shipped with Flutter's yellow-and-black "BOTTOM OVERFLOWED BY 4.0
        // PIXELS" banner drawn across it in a release build. A row that
        // cannot grow is wrong for every long value, not just that one.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                // Icon: 24px, left-aligned, 8px padding
                Icon(
                  icon,
                  size: 24,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                ),
                const SizedBox(width: 16),
                // Label + Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: TypographyTokens.fontSize4,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                          fontFamily: 'SF Pro Rounded',
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          // Cut with an ellipsis rather than mid-character.
                          // The account row's subtitle is an email address, and
                          // a long one was being sliced off at whatever pixel
                          // the row ran out at.
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: TypographyTokens.fontSize3,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                            fontFamily: 'SF Pro Rounded',
                          ),
                        ),
                    ],
                  ),
                ),
                // Trailing: right-aligned, 16px padding, 48×48 hit-box
                if (trailing != null) trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Signs out, then sends the app back through the root gate.
  ///
  /// The confirm button used to pop the sheet and navigate to the welcome
  /// screen, under a comment reading "Perform logout and navigate to welcome"
  /// -- it did only the second half. Nothing ever called signOut, so the
  /// Supabase session survived untouched and the next launch restored it: you
  /// appeared to log out, and came back signed in.
  Future<void> _performLogout() async {
    Navigator.pop(context);
    setState(() => _loggingOut = true);
    try {
      await ref.read(authNotifierProvider.notifier).logout();
      if (!mounted) return;
      // Back to the root rather than straight to welcome, so RootScreen makes
      // the call from the auth state it can now see.
      Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loggingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).couldNotSignOut(describeApiError(e)),
          ),
        ),
      );
    }
  }

  void _showLogoutConfirmation() {
    final avatarUrl = ref.read(currentUserProvider).value?.avatarUrl;

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Who is actually being signed out. This asked about "@alice" for
              // everyone, so it named an account nobody was signed in as.
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    foregroundImage:
                        avatarUrl == null ? null : NetworkImage(avatarUrl),
                    child: Icon(
                      Iconsax.user_copy,
                      size: 20,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: .5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _handle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: TypographyTokens.fontSize4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context).logOutQuestion,
                style: TextStyle(
                  fontSize: TypographyTokens.fontSize6,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context).ui(
                  'ui_settings_screen_you_will_need_to_sign_in_again_to_get_back_to_yo_3dc001',
                  'You will need to sign in again to get back to your account.',
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(AppLocalizations.of(context).cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: _performLogout,
                      child: Text(AppLocalizations.of(context).logOut),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.background,
      appBar: KyronAppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          strings.settings,
          style: TextStyle(
            fontSize: TypographyTokens.fontSize5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Account Group (3 items)
            _groupHeader(
              AppLocalizations.of(context).ui('ui_account', 'Account'),
            ),
            _settingsRow(
              icon: Iconsax.user_copy,
              label: _handle,
              subtitle: _email,
              trailing: TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, Routes.settingsChangeEmail),
                child: Text(AppLocalizations.of(context).changeEmail),
              ),
              helpText: AppLocalizations.of(context).ui(
                'ui_settings_profile_contact',
                'Your profile and contact information',
              ),
            ),
            // The real one, and now a real identifier rather than a column
            // nobody wrote to. This row showed "did:plc:abc…" and copied
            // "did:plc:abcdef1234567890abcdef12" -- the same invented
            // identifier for everyone, to anyone who tapped Copy -- and then
            // showed "No DID yet" to everybody forever.
            //
            // Read from the vault rather than from the profile: the profile
            // carries whatever the server last sent, and the identifier is
            // established by this device after sign-in.
            Consumer(
              builder: (context, ref, _) {
                final did = ref.watch(myDidProvider).asData?.value;
                return _settingsRow(
                  icon: Iconsax.document_copy,
                  label: did == null
                      ? AppLocalizations.of(context).literalnoDidYet
                      : _shortDid(did),
                  trailing: did == null
                      ? null
                      : TextButton(
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: did));
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context).didCopied,
                                ),
                              ),
                            );
                          },
                          child: Text(AppLocalizations.of(context).copy),
                        ),
                  helpText: AppLocalizations.of(context).ui(
                      'ui_settings_did_help', 'Your Decentralized Identifier'),
                );
              },
            ),
            Divider(
              height: 1,
              thickness: 0.33,
              color: scheme.onSurface.withOpacity(0.1),
            ),

            // Privacy & Safety.
            //
            // No "Private Account" row. It was a switch over a bool this
            // screen kept to itself: there is no such field on the account,
            // and nothing in the API asks about one, so every post stayed
            // exactly as public as it had been. A privacy promise that the
            // system cannot keep is worse than no promise, so it is gone
            // rather than left looking like protection.
            _groupHeader(AppLocalizations.of(context)
                .ui('ui_settings_privacy_safety', 'Privacy & Safety')),
            _settingsRow(
              icon: Iconsax.key_copy,
              label: AppLocalizations.of(context).literalpasswordLogin,
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () =>
                  Navigator.pushNamed(context, Routes.settingsPasswordLogin),
              helpText: AppLocalizations.of(context)
                  .ui('ui_settings_security', 'Security settings'),
            ),
            _settingsRow(
              icon: Iconsax.text_block_copy,
              label: AppLocalizations.of(context).mutedWordsAndTags,
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () => Navigator.pushNamed(context, Routes.mutedWords),
              helpText: AppLocalizations.of(context).ui(
                  'ui_settings_muted_words_help',
                  'Keep posts containing these out of your feed'),
            ),
            _settingsRow(
              icon: Iconsax.like_dislike_copy,
              label: AppLocalizations.of(context)
                  .ui('ui_feed_signals', 'Your feed signals'),
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () => Navigator.pushNamed(context, Routes.feedSignals),
              helpText: AppLocalizations.of(context).ui(
                'ui_feed_signals_help',
                'What Show more and Not interested are telling your feeds',
              ),
            ),
            _settingsRow(
              icon: Iconsax.volume_slash_copy,
              label:
                  AppLocalizations.of(context).literalmutedAndBlockedAccounts,
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () => Navigator.pushNamed(context, Routes.mutedAccounts),
              helpText: AppLocalizations.of(context).ui(
                'ui_settings_muted_blocked',
                'Who you have muted or blocked',
              ),
            ),
            if (SupabaseConfig.apiOrigin ==
                'https://kyron-play-test-api.onrender.com')
              _settingsRow(
                icon: Iconsax.wallet_copy,
                label: AppLocalizations.of(context)
                    .ui('ui_wallet_title', 'Wallet'),
                trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
                onTap: () => Navigator.pushNamed(context, Routes.wallet),
              ),
            _settingsRow(
              icon: Iconsax.shield_tick_copy,
              label: AppLocalizations.of(context)
                  .ui('ui_standing_title', 'Account status'),
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () => Navigator.pushNamed(context, Routes.accountStatus),
              helpText: AppLocalizations.of(context).ui(
                  'ui_settings_standing_help',
                  'Decisions about your account, and appeals'),
            ),
            _settingsRow(
              key: const ValueKey('settings-your-reports'),
              icon: Iconsax.flag_copy,
              label: AppLocalizations.of(context)
                  .ui('ui_reports_title', 'Your reports'),
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () => Navigator.pushNamed(context, Routes.yourReports),
              helpText: AppLocalizations.of(context).ui(
                'ui_reports_settings_help',
                'What you reported, and what came of it',
              ),
            ),
            // The team's queues, for the team. The server answers anybody
            // else with a 404, so this is only about not offering a door
            // that does not open.
            if (ref.watch(currentUserProvider).value?.isStaff ?? false)
              _settingsRow(
                icon: Iconsax.judge_copy,
                label: AppLocalizations.of(context)
                    .ui('ui_settings_moderation', 'Moderation'),
                trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
                onTap: () async {
                  // The staff second factor first, when one is enrolled and
                  // this session has not passed it.
                  if (!await passStaffSecondFactor(context)) return;
                  if (!context.mounted) return;
                  Navigator.pushNamed(context, Routes.moderation);
                },
                helpText: AppLocalizations.of(context).ui(
                    'ui_settings_moderation_help',
                    'Reports and appeals waiting for review'),
              ),
            if (ref.watch(currentUserProvider).value?.isStaff ?? false)
              _settingsRow(
                icon: Iconsax.shield_tick_copy,
                label: AppLocalizations.of(context)
                    .ui('ui_2fa_title', 'Two-step sign-in'),
                trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SecondFactorScreen(),
                  ),
                ),
                helpText: AppLocalizations.of(context)
                    .ui('ui_2fa_help', 'An authenticator code for staff tools'),
              ),
            Divider(
              height: 1,
              thickness: 0.33,
              color: scheme.onSurface.withOpacity(0.1),
            ),

            // Preferences: how the app behaves for this reader, on this
            // device. Was "Content & Display" and "App & Device", which split
            // font size from text scale's neighbours and put muting under
            // "device".
            _groupHeader(
              AppLocalizations.of(context).ui('ui_preferences', 'Preferences'),
            ),
            _settingsRow(
              icon: Iconsax.moon_copy,
              label: AppLocalizations.of(context)
                  .ui('ui_appearance', 'Appearance'),
              subtitle: AppLocalizations.of(context)
                  .themeName(ref.watch(preferencesProvider).theme),
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: _chooseTheme,
              helpText: AppLocalizations.of(context).ui(
                'ui_appearance_detail',
                'Light, dark, or whatever the phone is set to',
              ),
            ),
            _settingsRow(
              icon: Iconsax.text_copy,
              label: AppLocalizations.of(context).literalfontSize,
              subtitle: AppLocalizations.of(context).textScaleNameFor(
                ref.watch(preferencesProvider).textScale,
              ),
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () =>
                  Navigator.pushNamed(context, Routes.settingsFontSize),
              helpText: AppLocalizations.of(context)
                  .ui('ui_settings_text_size_help', 'Adjust text size'),
            ),
            _settingsRow(
              icon: Iconsax.global_copy,
              label: AppLocalizations.of(context).ui('ui_language', 'Language'),
              subtitle: ref.watch(preferencesProvider).language.nativeName,
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () =>
                  Navigator.pushNamed(context, Routes.settingsLanguage),
              helpText: AppLocalizations.of(context)
                  .ui('ui_language_detail', 'Choose your language'),
            ),
            _settingsRow(
              icon: Iconsax.notification_copy,
              label: AppLocalizations.of(context).literalpushNotifications,
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () =>
                  Navigator.pushNamed(context, Routes.settingsNotifications),
              helpText: AppLocalizations.of(context).ui(
                  'ui_settings_notifications_help', 'Notification preferences'),
            ),
            // One row where there were two. "Auto-Download" and "Data Saver"
            // were opposite names for the same thing, neither of them read
            // anywhere, and a phone with both switched on had no answer. The
            // help text says what this one actually does rather than promising
            // a general reduction nothing measures.
            //
            // No "Location" row either: there is no geolocation package in the
            // app and no location permission in the manifest, so "Allow
            // location access" granted nothing and denied nothing.
            _settingsRow(
              icon: Iconsax.save_add_copy,
              label: AppLocalizations.of(context).literaldataSaver,
              trailing: KyronToggle(
                value: ref.watch(preferencesProvider).dataSaver,
                onChanged: (value) =>
                    ref.read(preferencesProvider.notifier).setDataSaver(value),
                semanticsLabel: AppLocalizations.of(context)
                    .ui('ui_settings_data_saver', 'Data Saver'),
              ),
              helpText: AppLocalizations.of(context).ui(
                  'ui_settings_autoplay_help',
                  'Stop videos playing by themselves as you scroll'),
            ),
            Divider(
              height: 1,
              thickness: 0.33,
              color: scheme.onSurface.withOpacity(0.1),
            ),

            // Help & Support Group (3 items)
            _groupHeader(AppLocalizations.of(context).helpAndSupport),
            // No Help Centre row: help.kyron.so is on a domain Kyron does
            // not own, and never loaded.
            _settingsRow(
              icon: Iconsax.call_copy,
              label: AppLocalizations.of(context).literalcontactSupport,
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () =>
                  Navigator.pushNamed(context, Routes.settingsContactSupport),
              helpText: AppLocalizations.of(context)
                  .ui('ui_settings_team_help', 'Get help from our team'),
            ),
            _settingsRow(
              icon: Iconsax.message_edit_copy,
              label: AppLocalizations.of(context).literalsendFeedback,
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () =>
                  Navigator.pushNamed(context, Routes.settingsFeedback),
              helpText: AppLocalizations.of(context)
                  .ui('ui_settings_feedback_detail', 'Tell us what you think'),
            ),
            _settingsRow(
              icon: Iconsax.info_circle_copy,
              label: AppLocalizations.of(context).about,
              trailing: const Icon(Iconsax.arrow_right_3_copy, size: 20),
              onTap: () => Navigator.pushNamed(context, Routes.about),
              helpText: AppLocalizations.of(context).ui(
                  'ui_settings_about_help',
                  'Version, policies, status and the system log'),
            ),
            Divider(
              height: 1,
              thickness: 0.33,
              color: scheme.onSurface.withOpacity(0.1),
            ),

            // Danger Zone (1 item)
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: scheme.error.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
              ),
              child: _settingsRow(
                icon: Iconsax.logout_copy,
                label: AppLocalizations.of(context).logOut,
                subtitle: _handle,
                trailing: _loggingOut
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Iconsax.arrow_right_3_copy,
                        size: 20,
                        color: Colors.red,
                      ),
                // Null while signing out, so a second tap cannot start another
                // sign-out over the top of the first.
                onTap: _loggingOut ? null : _showLogoutConfirmation,
              ),
            ),
            // Required of any app that lets people make an account, and only
            // findable if it is where people look: here, beside signing out.
            _settingsRow(
              key: const ValueKey('settings-delete-account'),
              icon: Iconsax.trash_copy,
              label: AppLocalizations.of(context)
                  .ui('ui_delete_account', 'Delete account'),
              trailing: const Icon(
                Iconsax.arrow_right_3_copy,
                size: 20,
                color: Colors.red,
              ),
              onTap: _loggingOut
                  ? null
                  : () => Navigator.pushNamed(context, Routes.deleteAccount),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
