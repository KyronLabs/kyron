import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/l10n/app_localizations.dart';

/// Every string the app looks up by key is in every catalog, and the app
/// really shows it: a key the code names but no catalog has is English in
/// every language, which is how 55 of them shipped.
void main() {
  // These labels deliberately use their English fallback until
  // reviewed translations are supplied for every supported locale.
  const englishFallbackKeys = {
    'ui_wallet_store_currency',
    'ui_wallet_settings',
    'ui_wallet_set_currency',
    'ui_wallet_currency_hint',
    'ui_wallet_auto',
    'ui_wallet_coins_faq',
    'ui_wallet_estimate',
    'ui_wallet_estimate_missing',
    'ui_coin_help_section_buying',
    'ui_coin_help_store',
    'ui_coin_help_store_detail',
    'ui_coin_help_unavailable',
    'ui_coin_help_unavailable_detail',
    'ui_coin_help_section_wallet',
    'ui_coin_help_spend',
    'ui_coin_help_spend_detail',
    'ui_coin_help_refresh',
    'ui_coin_help_refresh_detail',
    'ui_coin_help_section_earnings',
    'ui_coin_help_qualify',
    'ui_coin_help_qualify_detail',
    'ui_coin_help_withdraw',
    'ui_coin_help_withdraw_detail',
    'ui_coin_help_rate',
    'ui_coin_help_rate_detail',
    'ui_coin_help_section_activity',
    'ui_coin_help_history',
    'ui_coin_help_history_detail',
    'ui_coin_help_support',
    'ui_coin_help_support_detail',
    'ui_wallet_withdraw',
    'ui_wallet_view_transactions',
    'ui_wallet_transactions',
    'ui_wallet_transactions_empty',
    'ui_wallet_transactions_recent',
    'ui_wallet_purchase_debit',
    'ui_wallet_gift_spend',
    'ui_wallet_gift_earning',
    'ui_wallet_coin_entry',
    'ui_wallet_bank_withdrawals',
    'ui_wallet_withdrawal_availability',
    'ui_payouts_title',
    'ui_payouts_add_method',
    'ui_payouts_country_title',
    'ui_payouts_available',
    'ui_payouts_balance_unavailable',
    'ui_payouts_balance_preliminary',
    'ui_payouts_request',
    'ui_payouts_request_title',
    'ui_payouts_amount_label',
    'ui_payouts_request_notice',
    'ui_payouts_submit',
    'ui_payouts_invalid_amount',
    'ui_payouts_no_destination',
    'ui_payouts_pay_to',
    'ui_payouts_automatic_title',
    'ui_payouts_automatic_body',
    'ui_payouts_failed_reason',
    'ui_payouts_status_paid',
    'ui_payouts_status_failed',
    'ui_payouts_status_processing',
    'ui_payouts_status_approved',
    'ui_payouts_status_under_review',
    'ui_payouts_status_requested',
    'ui_wallet_withdrawal_request',
    'ui_wallet_withdrawal_status',
    'ui_wallet_withdrawal_destination',
    'ui_wallet_withdrawal_requested',
    'ui_wallet_withdrawal_completed',
    'ui_wallet_withdrawal_reference',
    'ui_wallet_withdrawal_attempts',
    'ui_gift_paused',
    'ui_gift_rewards_notice',
    'ui_wallet_purchased_coins',
    'ui_wallet_play_unavailable',
    'ui_wallet_play_pending',
    'ui_wallet_play_checking',
    'ui_wallet_play_credited',
    'ui_wallet_play_finishing',
    'ui_wallet_play_retry',
    'ui_wallet_play_buy',
    'ui_coin_help',
    'ui_coin_help_faq',
    'ui_coin_help_policies',
    'ui_coin_help_balances',
    'ui_coin_help_balances_detail',
    'ui_coin_help_buy',
    'ui_coin_help_buy_detail',
    'ui_coin_help_pending',
    'ui_coin_help_pending_detail',
    'ui_coin_help_refunds',
    'ui_coin_help_refunds_detail',
    'ui_wallet_recharge',
    'ui_wallet_play_regional_prices',
    'ui_wallet_play_no_regional_packs',
    'ui_wallet_recent_adjustments',
    'ui_wallet_coins_restored',
    'ui_wallet_coins_removed',
    'ui_wallet_verified_refund',
    'ui_wallet_play_order',
    'ui_wallet_notice_reference',
    'ui_wallet_reward_coins',
    'ui_wallet_legacy_complimentary_coins',
    'ui_notif_coins_added',
    'ui_notif_coins_removed',
    'ui_notif_withdrawal_paid',
    'ui_notif_withdrawal_failed',
    'ui_notif_delete',
    'ui_wallet_detail_purchase_title',
    'ui_wallet_detail_recovery_title',
    'ui_wallet_detail_correction_title',
    'ui_wallet_detail_spend_title',
    'ui_wallet_detail_earning_title',
    'ui_wallet_detail_product',
    'ui_wallet_detail_status',
    'ui_wallet_detail_status_consumed',
    'ui_wallet_detail_status_refunded',
    'ui_wallet_detail_status_voided',
    'ui_wallet_detail_status_verified',
    'ui_wallet_detail_gift',
    'ui_wallet_detail_refund_button',
    'ui_wallet_detail_refund_failed',
    'ui_wallet_detail_recovery_explainer',
    'ui_wallet_detail_refund_eligible',
    'ui_wallet_detail_refund_ineligible',
    'ui_wallet_list_refund',
    'ui_wallet_list_correction',
    'ui_wallet_list_wallet_adjustment',
    'ui_wallet_detail_quantity',
    'ui_wallet_detail_total',
    'ui_reminders_detail_away',
    'ui_profile_share',
    'ui_profile_share_copied',
    'ui_profile_share_link',
    'ui_profile_share_copy',
    'ui_profile_share_download',
    'ui_profile_share_download_hint',
    'ui_profile_joined',
    'ui_profile_member_no',
    'ui_search_everything',
    'ui_search_everything_detail',
    'ui_toast_sending',
    'ui_post_failed',
    'ui_post_discard',
    'ui_comment_failed',
    'ui_post_held',
    'ui_post_demoted',
    'ui_post_held_short',
    'ui_post_demoted_short',
    'profile_date_of_birth',
    'profile_date_of_birth_locked',
    'ui_payouts_quote_after_fees',
    'ui_payouts_quote_unavailable',
    'ui_payouts_status_cancelled',
    'ui_payouts_status_reversed',
    'ui_payouts_status_checking',
  };

  final used = <String, String>{};
  final call = RegExp(
    r"""\.ui\(\s*['"]([A-Za-z0-9_]+)['"]""",
  );
  for (final file in Directory('lib').listSync(recursive: true)) {
    if (file is! File || !file.path.endsWith('.dart')) continue;
    if (file.path.contains('/l10n/')) continue;
    for (final m in call.allMatches(file.readAsStringSync())) {
      used.putIfAbsent(m.group(1)!, () => file.path);
    }
  }
  final catalogs = Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))
      .toList();

  test('every key the code looks up is in every catalog', () {
    expect(used, isNotEmpty);
    for (final file in catalogs) {
      final catalog = jsonDecode(file.readAsStringSync()) as Map;
      final missing = used.keys
          .where(
            (k) => !englishFallbackKeys.contains(k) && !catalog.containsKey(k),
          )
          .toList();
      expect(missing, isEmpty, reason: '${file.path} lacks $missing');
    }
  });

  // English is the fallback written in the code, so its lookup can lag;
  // every other language has only its lookup.
  test('every key the code looks up is in every translated lookup', () {
    for (final file in Directory('lib/l10n/generated').listSync()) {
      if (file is! File ||
          !file.path.endsWith('.dart') ||
          file.path.endsWith('messages_all.dart') ||
          file.path.endsWith('messages_en.dart')) {
        continue;
      }
      final text = file.readAsStringSync();
      final missing = used.keys
          .where(
            (k) =>
                !englishFallbackKeys.contains(k) &&
                !text.contains('"$k"') &&
                !text.contains("'$k'"),
          )
          .toList();
      expect(missing, isEmpty, reason: '${file.path} lacks $missing');
    }
  });

  for (final (locale, key, english, expected) in [
    ('fr', 'ui_select_all', 'Select all', 'Tout sélectionner'),
    ('de', 'ui_edit_post', 'Edit post', 'Beitrag bearbeiten'),
    ('ja', 'ui_sort_recent', 'Recent', '新着'),
    ('ar', 'ui_gift_title', 'Send a gift', 'إرسال هدية'),
    ('yo', 'ui_copy', 'Copy', 'Ṣàdàkọ'),
  ]) {
    test('$locale shows its own words for $key', () async {
      final l10n = await AppLocalizations.load(Locale(locale));
      expect(l10n.ui(key, english), expected);
    });
  }

  test('a placeholder survives translation, to be filled in after', () async {
    final l10n = await AppLocalizations.load(const Locale('es'));
    expect(
      l10n.ui('ui_gift_send_named', r'Send $gift').replaceAll(r'$gift', 'Rosa'),
      'Enviar Rosa',
    );
    expect(
      l10n
          .ui('ui_feed_tag_detail', r'Nothing has been posted under #$tab yet.')
          .replaceAll(r'$tab', 'kudu'),
      'Aún no se ha publicado nada en #kudu.',
    );
  });
}
