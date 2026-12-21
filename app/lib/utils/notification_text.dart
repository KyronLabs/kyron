// lib/utils/notification_text.dart
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/account_standing.dart';
import '../models/gift.dart';
import '../models/notification_model.dart';
import '../repositories/moderation_repository.dart';
import 'local_date.dart';

/// What a person did, after their name: "liked your post".
///
/// [gift] names which one, for a gift row: "sent a Fire to your post".
String notificationAction(
  AppLocalizations l10n,
  NotificationType type, {
  GiftNote? gift,
}) =>
    switch (type) {
      NotificationType.like => l10n.ui('ui_notif_liked', 'liked your post'),
      NotificationType.comment =>
        l10n.ui('ui_notif_replied', 'replied to your post'),
      NotificationType.follow => l10n.ui('ui_notif_followed', 'followed you'),
      NotificationType.repost =>
        l10n.ui('ui_notif_reposted', 'reposted your post'),
      NotificationType.mention =>
        l10n.ui('ui_notif_mentioned', 'mentioned you'),
      NotificationType.gift => switch (gift) {
          null => l10n.ui('ui_notif_gift', 'sent a gift to your post'),
          GiftNote(onComment: true) => l10n
              .ui('ui_notif_gift_comment', r'sent a $gift to your comment')
              .replaceAll(r'$gift', gift.name),
          _ => l10n
              .ui('ui_notif_gift_named', r'sent a $gift to your post')
              .replaceAll(r'$gift', gift.name),
        },
      // Never shown after a name: these rows have none.
      NotificationType.account ||
      NotificationType.report ||
      NotificationType.purchase ||
      NotificationType.refund ||
      NotificationType.withdrawal =>
        '',
    };

/// A rule, in the reader's language. [ReportReason]'s own labels are
/// English, and are for the team's screens.
String ruleLabel(AppLocalizations l10n, ReportReason reason) =>
    switch (reason) {
      ReportReason.spam => l10n.ui('ui_rule_spam', 'Spam'),
      ReportReason.harassment =>
        l10n.ui('ui_rule_harassment', 'Harassment or bullying'),
      ReportReason.hate => l10n.ui('ui_rule_hate', 'Hate speech'),
      ReportReason.violence =>
        l10n.ui('ui_rule_violence', 'Violence or threats'),
      ReportReason.selfHarm =>
        l10n.ui('ui_rule_self_harm', 'Suicide or self-harm'),
      ReportReason.sexualContent =>
        l10n.ui('ui_rule_sexual_content', 'Adult content'),
      ReportReason.childSafety =>
        l10n.ui('ui_rule_child_safety', 'Child safety'),
      ReportReason.misinformation =>
        l10n.ui('ui_rule_misinformation', 'False information'),
      ReportReason.impersonation =>
        l10n.ui('ui_rule_impersonation', 'Impersonation'),
      ReportReason.intellectualProperty =>
        l10n.ui('ui_rule_intellectual_property', 'Intellectual property'),
      ReportReason.illegalGoods =>
        l10n.ui('ui_rule_illegal_goods', 'Illegal goods or services'),
      ReportReason.somethingElse =>
        l10n.ui('ui_rule_something_else', 'Something else'),
    };

/// What a rule covers, under its name on the report screen.
String ruleDetail(AppLocalizations l10n, ReportReason reason) =>
    switch (reason) {
      ReportReason.spam => l10n.ui('ui_rule_detail_spam',
          'Repetitive, misleading, or unwanted promotion.'),
      ReportReason.harassment => l10n.ui('ui_rule_detail_harassment',
          'Targeted abuse, threats, or unwanted contact.'),
      ReportReason.hate =>
        l10n.ui('ui_rule_detail_hate', 'Attacks on people for who they are.'),
      ReportReason.violence => l10n.ui('ui_rule_detail_violence',
          'Threatening, glorifying, or inciting harm.'),
      ReportReason.selfHarm => l10n.ui(
          'ui_rule_detail_self_harm', 'Encouraging or depicting self-harm.'),
      ReportReason.sexualContent => l10n.ui('ui_rule_detail_sexual_content',
          'Sexual content shown without warning.'),
      ReportReason.childSafety => l10n.ui('ui_rule_detail_child_safety',
          'Anything endangering or sexualising a minor.'),
      ReportReason.misinformation => l10n.ui('ui_rule_detail_misinformation',
          'Misleading claims about health, elections, or events.'),
      ReportReason.impersonation => l10n.ui(
          'ui_rule_detail_impersonation', 'Pretending to be someone else.'),
      ReportReason.intellectualProperty => l10n.ui(
          'ui_rule_detail_intellectual_property',
          'Uses your work or trademark without permission.'),
      ReportReason.illegalGoods => l10n.ui('ui_rule_detail_illegal_goods',
          'Selling or promoting something unlawful.'),
      ReportReason.somethingElse => l10n.ui('ui_rule_detail_something_else',
          'None of the above. Tell us what is wrong.'),
    };

/// What was reported, as a noun: "A post".
String reportedThing(AppLocalizations l10n, ReportTarget? target) =>
    switch (target) {
      ReportTarget.comment => l10n.ui('ui_reports_a_reply', 'A reply'),
      ReportTarget.user => l10n.ui('ui_reports_an_account', 'An account'),
      ReportTarget.communityMessage =>
        l10n.ui('ui_reports_a_message', 'A community chat message'),
      ReportTarget.post || null => l10n.ui('ui_reports_a_post', 'A post'),
    };

/// A row from Kyron rather than from a person: what it says, and the line
/// under it.
({String headline, String? detail}) moderationText(
  AppLocalizations l10n,
  NotificationModel row, {
  String? locale,
}) {
  final wallet = row.wallet;
  if (row.type == NotificationType.purchase) {
    final coins = wallet?.coins ?? 0;
    const message = r'$coins Kyron Coins were added to your wallet';
    final added = l10n.ui('ui_notif_coins_added', message);
    return (
      headline: added.replaceAll(r'$coins', '$coins'),
      detail: wallet?.orderId,
    );
  }
  if (row.type == NotificationType.refund) {
    final coins = wallet?.coins ?? 0;
    const message = r'$coins coins were removed — Google Play refund';
    final removed = l10n.ui('ui_notif_coins_removed', message);
    return (
      headline: removed.replaceAll(r'$coins', '$coins'),
      detail: wallet?.orderId,
    );
  }
  final withdrawal = row.withdrawal;
  if (row.type == NotificationType.withdrawal) {
    final coins = withdrawal?.coins ?? 0;
    if (withdrawal?.failed ?? false) {
      const failed = r'Your withdrawal of $coins coins did not go through';
      return (
        headline: l10n
            .ui('ui_notif_withdrawal_failed', failed)
            .replaceAll(r'$coins', '$coins'),
        detail: null,
      );
    }
    const paid = r'Your withdrawal of $coins coins was paid';
    return (
      headline: l10n
          .ui('ui_notif_withdrawal_paid', paid)
          .replaceAll(r'$coins', '$coins'),
      detail: null,
    );
  }
  final account = row.account;
  if (row.type == NotificationType.report) {
    final report = row.report;
    final headline = report?.actioned ?? false
        ? l10n.ui(
            'ui_notif_report_actioned',
            'We acted on something you '
                'reported. Thank you for telling us.')
        : l10n.ui(
            'ui_notif_report_dismissed',
            'We looked at something you '
                'reported and did not find that it broke our rules.');
    final detail = [
      if (report != null)
        l10n
            .ui('ui_notif_reported_for', r'Reported for: $reason')
            .replaceAll(r'$reason', ruleLabel(l10n, report.reason)),
      if (row.postSnippet != null) row.postSnippet!,
    ].join(' · ');
    return (headline: headline, detail: detail.isEmpty ? null : detail);
  }
  if (account == null) {
    return (
      headline: l10n.ui('ui_notif_account_update', 'Your account was updated'),
      detail: null,
    );
  }
  final number = '${account.number}';
  final headline = switch (account.event) {
    'appeal' => account.overturned
        ? l10n
            .ui('ui_notif_appeal_accepted',
                r'Your appeal on case $number was accepted')
            .replaceAll(r'$number', number)
        : l10n
            .ui('ui_notif_appeal_upheld',
                r'We looked at your appeal on case $number again, and the decision stands')
            .replaceAll(r'$number', number),
    'reversal' => l10n
        .ui('ui_notif_reversed', r'We reversed case $number')
        .replaceAll(r'$number', number),
    _ => _decision(l10n, account, locale),
  };
  final detail = account.event == 'decision'
      ? [
          l10n
              .ui('ui_notif_case', r'Case $number · $rule')
              .replaceAll(r'$number', number)
              .replaceAll(r'$rule', ruleLabel(l10n, account.rule)),
          if (row.postSnippet != null) row.postSnippet!,
        ].join(' · ')
      : null;
  return (headline: headline, detail: detail);
}

String _decision(
  AppLocalizations l10n,
  AccountNoticeRow account,
  String? locale,
) =>
    switch (account.kind) {
      ModerationKind.remove => switch (account.target) {
          ReportTarget.post =>
            l10n.ui('ui_notif_removed_post', 'Your post was removed'),
          ReportTarget.comment =>
            l10n.ui('ui_notif_removed_reply', 'Your reply was removed'),
          ReportTarget.communityMessage => l10n.ui('ui_notif_removed_message',
              'Your message in a community chat was removed'),
          _ => l10n.ui(
              'ui_notif_removed_other', 'Something you posted was removed'),
        },
      ModerationKind.warn =>
        l10n.ui('ui_notif_warned', 'Your account has a warning'),
      ModerationKind.suspend => account.endsAt == null
          ? l10n.ui('ui_notif_suspended', 'Your account is suspended')
          : l10n
              .ui('ui_notif_suspended_until',
                  r'Your account is suspended until $date')
              .replaceAll(
                r'$date',
                localDate(locale, DateFormat.yMMMd, account.endsAt!),
              ),
      ModerationKind.ban =>
        l10n.ui('ui_notif_banned', 'Your account has been banned'),
    };
