// lib/screens/verification_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import '../models/verification.dart';
import '../providers/current_user_provider.dart';
import '../providers/verification_provider.dart';
import '../routes.dart';
import '../utils/api_error_message.dart';
import '../widgets/action_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/kyron_app_bar.dart';
import '../widgets/stamp.dart';
import '../widgets/toast.dart';
import '../widgets/verified_badge.dart';
import 'account_status_screen.dart' show Quote, readerLocale, standingDay;

enum _Step { overview, requirements, application }

class VerificationScreen extends ConsumerWidget {
  const VerificationScreen({super.key}) : _step = _Step.overview;
  const VerificationScreen._(this._step);
  final _Step _step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(verificationStatusProvider);
    return Scaffold(
      appBar: KyronAppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy),
          onPressed: () => Navigator.pop(context),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        title: Text(
          switch (_step) {
            _Step.overview => AppLocalizations.of(context)
                .ui('ui_verify_title', 'Verification'),
            _Step.requirements => AppLocalizations.of(context)
                .ui('ui_verify_title', 'Verification'),
            _Step.application =>
              AppLocalizations.of(context).ui('ui_verify_step_ask', 'Ask'),
          },
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(verificationStatusProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              SpacingTokens.space20,
              SpacingTokens.space8,
              SpacingTokens.space20,
              SpacingTokens.space40,
            ),
            children: [
              if (_step == _Step.overview) ...[
                const _Hero(),
                const SizedBox(height: SpacingTokens.space16),
                Text(
                  AppLocalizations.of(context).ui(
                    'ui_verify_intro',
                    'The badge says somebody on the Kyron team checked this account is who it says it is. It gives no extra reach, and it is not for sale.',
                  ),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: SpacingTokens.space24),
                StampStrip(
                  panels: [
                    (
                      title: AppLocalizations.of(context)
                          .ui('ui_verify_step_ask', 'Ask'),
                      detail: AppLocalizations.of(context).ui(
                        'ui_verify_step_ask_detail',
                        'Who you are, and a link\nthat proves it',
                      ),
                    ),
                    (
                      title: AppLocalizations.of(context)
                          .ui('ui_verify_step_check', 'A person\nchecks'),
                      detail: AppLocalizations.of(context).ui(
                        'ui_verify_step_check_detail',
                        'Somebody on the team\nfollows your links',
                      ),
                    ),
                    (
                      title: AppLocalizations.of(context)
                          .ui('ui_verify_step_badge', 'The badge'),
                      detail: AppLocalizations.of(context).ui(
                        'ui_verify_step_badge_detail',
                        'Beside your name,\neverywhere it shows',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SpacingTokens.space32),
              ],
              state.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(SpacingTokens.space24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => EmptyState(
                  art: EmptyArt.offline,
                  title: AppLocalizations.of(context).ui(
                    'ui_verify_load_failed',
                    'Could not load where you stand',
                  ),
                  detail: describeApiError(error, sessionIsLive: true),
                  action: AppLocalizations.of(context)
                      .ui('ui_try_again', 'Try again'),
                  onAction: () => ref.invalidate(verificationStatusProvider),
                ),
                data: (state) {
                  return switch (_step) {
                    _Step.overview => _Now(state: state),
                    _Step.requirements => _Requirements(state: state),
                    _Step.application => _Ask(state: state),
                  };
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final title = AppLocalizations.of(context)
        .ui('ui_verify_hero', 'Get verified on Kyron');
    return Padding(
      padding: const EdgeInsets.only(top: SpacingTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(child: VerifiedBadge(size: 40)),
          const SizedBox(height: SpacingTokens.space16),
          Semantics(
              header: true,
              child: Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .headlineLarge
                      ?.copyWith(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}

/// Whatever applies now.
class _Now extends StatelessWidget {
  final VerificationState state;
  const _Now({required this.state});

  @override
  Widget build(BuildContext context) {
    final request = state.request;
    if (state.verified) return _Verified(since: state.verifiedAt);
    if (state.pending && request != null) return _Waiting(request: request);
    if (request?.status == VerificationRequestStatus.denied &&
        !state.canApply &&
        state.nextApplyAt != null) {
      return _NotYet(request: request!, again: state.nextApplyAt!);
    }
    return ActionButton(
        label: AppLocalizations.of(context)
            .ui('ui_verify_before', 'Before you ask'),
        onPressed: () => _openStep(context, _Step.requirements));
  }
}

Future<void> _openStep(BuildContext context, _Step step) async {
  final sent = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => VerificationScreen._(step)),
  );
  if (sent == true && step == _Step.application && context.mounted) {
    Navigator.of(context).pop(true);
  }
}

class _Verified extends StatelessWidget {
  final DateTime? since;
  const _Verified({this.since});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const VerifiedBadge(size: 36),
            const SizedBox(width: SpacingTokens.space12),
            Expanded(
              child: Text(
                AppLocalizations.of(context)
                    .ui('ui_verify_done', 'You\'re verified'),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: SpacingTokens.space12),
        Text(
          [
            if (since != null)
              AppLocalizations.of(context)
                  .ui('ui_verify_since', 'Since {date}.')
                  .replaceAll('{date}',
                      standingDay(since!, locale: readerLocale(context))),
            AppLocalizations.of(context).ui(
              'ui_verify_keeps',
              'The badge stays while your name does. Change your name and it comes off until somebody checks the new one.',
            ),
          ].join(' '),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _Waiting extends ConsumerStatefulWidget {
  final VerificationRequestView request;
  const _Waiting({required this.request});

  @override
  ConsumerState<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends ConsumerState<_Waiting> {
  bool _withdrawing = false;

  Future<void> _withdraw() async {
    setState(() => _withdrawing = true);
    try {
      await ref.read(verificationRepositoryProvider).withdraw();
      ref.invalidate(verificationStatusProvider);
      if (mounted) {
        Toast.show(
          context,
          AppLocalizations.of(context)
              .ui('ui_verify_withdrawn', 'Request withdrawn.'),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _withdrawing = false);
      Toast.show(context, describeApiError(error, sessionIsLive: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppLocalizations.of(context)
              .ui('ui_verify_waiting', 'Request {number} is with a person')
              .replaceAll('{number}', '${request.number}'),
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: SpacingTokens.space8),
        Text(
          AppLocalizations.of(context)
              .ui(
                'ui_verify_waiting_detail',
                'Sent {date}, as {category}. You will get a notification when it is decided.',
              )
              .replaceAll('{date}',
                  standingDay(request.createdAt, locale: readerLocale(context)))
              .replaceAll(
                '{category}',
                categoryLabel(
                  request.category,
                  AppLocalizations.of(context),
                ).toLowerCase(),
              ),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: SpacingTokens.space16),
        ActionButton(
          label: AppLocalizations.of(context)
              .ui('ui_verify_withdraw', 'Withdraw the request'),
          kind: ActionButtonKind.outlined,
          busy: _withdrawing,
          onPressed: _withdraw,
        ),
      ],
    );
  }
}

class _NotYet extends StatelessWidget {
  final VerificationRequestView request;
  final DateTime again;
  const _NotYet({required this.request, required this.again});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)
              .ui('ui_verify_denied', 'Request {number} was not approved')
              .replaceAll('{number}', '${request.number}'),
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (request.response != null) ...[
          const SizedBox(height: SpacingTokens.space8),
          Quote(request.response!),
        ],
        const SizedBox(height: SpacingTokens.space12),
        Text(
          AppLocalizations.of(context)
              .ui('ui_verify_again', 'You can ask again from {date}.')
              .replaceAll(
                  '{date}', standingDay(again, locale: readerLocale(context))),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _Requirements extends ConsumerWidget {
  const _Requirements({required this.state});
  final VerificationState state;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final faint = scheme.onSurfaceVariant;
    final missing = state.requirements.where((r) => !r.met).toList();
    final profileFixes = missing.any(
      (r) => const {'photo', 'name', 'bio'}.contains(r.key),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.ui('ui_verify_before', 'Before you ask'),
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: SpacingTokens.space8),
        for (final r in state.requirements)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  r.met ? Iconsax.tick_circle : Iconsax.record_copy,
                  size: 20,
                  color: r.met ? scheme.primary : faint,
                ),
                const SizedBox(width: SpacingTokens.space12),
                Expanded(
                  child: Text(
                    requirementLabel(r.key, r.label, l10n),
                    style: TextStyle(color: r.met ? null : faint),
                  ),
                ),
              ],
            ),
          ),
        if (profileFixes)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () async {
                await Navigator.pushNamed(context, Routes.editProfile);
                ref.invalidate(verificationStatusProvider);
                ref.read(currentUserProvider.notifier).refresh();
              },
              icon: const Icon(Iconsax.edit_2_copy, size: 18),
              label: Text(
                l10n.ui('ui_verify_edit_profile', 'Edit your profile'),
              ),
            ),
          ),
        const SizedBox(height: SpacingTokens.space24),
        ActionButton(
            label: l10n.ui('continueAction', 'Continue'),
            onPressed: state.eligible && state.canApply
                ? () => _openStep(context, _Step.application)
                : null),
        if (!state.eligible) ...[
          const SizedBox(height: SpacingTokens.space8),
          Text(
            l10n.ui(
              'ui_verify_need_ticks',
              'Everything above needs a tick before you can ask.',
            ),
            style: TextStyle(color: faint),
          ),
        ],
      ],
    );
  }
}

/// What is still needed, and the form.
class _Ask extends ConsumerStatefulWidget {
  final VerificationState state;
  const _Ask({required this.state});

  @override
  ConsumerState<_Ask> createState() => _AskState();
}

class _AskState extends ConsumerState<_Ask> {
  VerificationCategory _category = VerificationCategory.creator;
  final _about = TextEditingController();
  final _links = [TextEditingController()];
  bool _sending = false;
  String? _error;

  static const minAbout = 30;

  @override
  void dispose() {
    _about.dispose();
    for (final link in _links) {
      link.dispose();
    }
    super.dispose();
  }

  List<String> get _validLinks => [
        for (final link in _links)
          if (RegExp(r'^https?://\S+\.\S+').hasMatch(link.text.trim()))
            link.text.trim(),
      ];

  bool get _canSend =>
      !_sending &&
      widget.state.eligible &&
      widget.state.canApply &&
      _about.text.trim().length >= minAbout &&
      _validLinks.isNotEmpty;

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(verificationRepositoryProvider).apply(
            category: _category,
            about: _about.text.trim(),
            links: _validLinks,
          );
      ref.invalidate(verificationStatusProvider);
      if (mounted) {
        Toast.show(
          context,
          AppLocalizations.of(context)
              .ui('ui_verify_sent', 'Sent. A person will look at it.'),
        );
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = describeApiError(error, sessionIsLive: true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.ui('ui_verify_about', 'Who you are'),
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: SpacingTokens.space12),
        Wrap(
          spacing: SpacingTokens.space8,
          runSpacing: SpacingTokens.space8,
          children: [
            for (final category in VerificationCategory.values)
              ChoiceChip(
                label: Text(categoryLabel(category, l10n)),
                selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: SpacingTokens.space16),
        TextField(
          controller: _about,
          maxLines: 5,
          maxLength: 1000,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.ui('ui_verify_about', 'Who you are'),
            alignLabelWithHint: true,
            hintText: l10n.ui(
              'ui_verify_about_hint',
              'I write about birds here and on my own site.',
            ),
            helperMaxLines: 3,
            helperText: l10n.ui(
              'ui_verify_about_help',
              'In your own words, what the reviewer should know.',
            ),
          ),
        ),
        const SizedBox(height: SpacingTokens.space8),
        for (var i = 0; i < _links.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: SpacingTokens.space8),
            child: TextField(
              controller: _links[i],
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: i == 0
                    ? l10n.ui('ui_verify_link_first', 'Where we can check')
                    : l10n.ui('ui_verify_link_more', 'Another link'),
                hintText: 'https://',
                prefixIcon: const Icon(Iconsax.link_21_copy, size: 18),
              ),
            ),
          ),
        if (_links.length < 3)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  setState(() => _links.add(TextEditingController())),
              icon: const Icon(Iconsax.add_copy, size: 18),
              label: Text(l10n.ui('ui_verify_add_link', 'Add another link')),
            ),
          ),
        Text(
          l10n.ui(
            'ui_verify_links_help',
            'A site or another profile that says this Kyron account is yours: put your Kyron name, or a link to your profile, on it. Kyron never asks for ID documents.',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (_error != null) ...[
          const SizedBox(height: SpacingTokens.space12),
          Text(
            _error!,
            style: TextStyle(
              color: scheme.error,
              fontSize: TypographyTokens.fontSize2,
            ),
          ),
        ],
        const SizedBox(height: SpacingTokens.space16),
        ActionButton(
          label: l10n.ui('ui_verify_ask', 'Ask to be verified'),
          icon: Iconsax.send_2_copy,
          expand: true,
          busy: _sending,
          onPressed: _canSend ? _send : null,
        ),
      ],
    );
  }
}

/// [category]'s name in the reader's language.
String categoryLabel(VerificationCategory category, AppLocalizations l10n) =>
    switch (category) {
      VerificationCategory.creator => l10n.ui(
          'ui_verify_cat_creator',
          'Creator',
        ),
      VerificationCategory.publicFigure => l10n.ui(
          'ui_verify_cat_public',
          'Public figure',
        ),
      VerificationCategory.journalist => l10n.ui(
          'ui_verify_cat_journalist',
          'Journalist',
        ),
      VerificationCategory.organisation => l10n.ui(
          'ui_verify_cat_org',
          'Organisation or brand',
        ),
      VerificationCategory.other => l10n.ui(
          'ui_verify_cat_other',
          'Something else',
        ),
    };

/// A requirement in the reader's language. The server sends English; the
/// number of days in it is the server's, so it is read from there.
String requirementLabel(String key, String english, AppLocalizations l10n) {
  final days = RegExp(r'\d+').firstMatch(english)?.group(0) ?? '';
  final text = switch (key) {
    'photo' => l10n.ui('ui_verify_req_photo', 'A profile photo'),
    'name' => l10n.ui('ui_verify_req_name', 'Your name on the profile'),
    'bio' => l10n.ui('ui_verify_req_bio', 'A bio that says who you are'),
    'age' => l10n.ui(
        'ui_verify_req_age',
        'An account at least {days} days old',
      ),
    'standing' => l10n.ui(
        'ui_verify_req_standing',
        'Nothing on your record in the last {days} days',
      ),
    _ => english,
  };
  return text.replaceAll('{days}', days);
}
