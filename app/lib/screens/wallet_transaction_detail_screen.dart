// lib/screens/wallet_transaction_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import '../models/gift.dart';
import '../providers/gifts_provider.dart';
import '../routes.dart';
import '../services/app_browser.dart';
import '../widgets/action_button.dart';
import '../widgets/kyron_app_bar.dart';
import '../widgets/wallet_receipt.dart';
import '../widgets/toast.dart';

/// What one row of the wallet's history actually was: the coins, the day,
/// and -- where money changed hands with Google Play -- the order, the
/// product, the money, the state of the purchase, and the reader's refund
/// standing.
class WalletTransactionDetailScreen extends ConsumerStatefulWidget {
  const WalletTransactionDetailScreen({required this.row, super.key});

  final WalletTransaction row;

  /// Refunds are Google Play's to give, never Kyron's. The order history is
  /// where a buyer asks for one; on Android the link opens the Play Store
  /// app itself, which is also why this must leave the app rather than open
  /// in Kyron's browser -- Google refuses its accounts inside a web view.
  static const _playOrderHistory =
      'https://play.google.com/store/account/orderhistory';

  @override
  ConsumerState<WalletTransactionDetailScreen> createState() =>
      _WalletTransactionDetailScreenState();
}

class _WalletTransactionDetailScreenState
    extends ConsumerState<WalletTransactionDetailScreen> {
  late WalletTransaction _row = widget.row;

  Future<void> _refresh() async {
    final rows = await ref.read(giftsRepositoryProvider).transactions();
    if (!mounted) return;
    for (final row in rows) {
      if (row.id == _row.id) {
        setState(() => _row = row);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;
    final row = _row;
    final isAdjustment = row.kind == 'RECOVERY' || row.kind == 'CORRECTION';

    final label = switch (row.kind) {
      'PURCHASE_GRANT' => strings.ui(
          'ui_wallet_detail_purchase_title',
          'Coins purchased',
        ),
      'RECOVERY' => strings.ui(
          'ui_wallet_detail_recovery_title',
          'Refund \u2014 coins removed',
        ),
      'CORRECTION' => strings.ui(
          'ui_wallet_detail_correction_title',
          'Coins restored',
        ),
      'PURCHASE_SPEND' ||
      'REWARD_SPEND' ||
      'SPEND' =>
        strings.ui('ui_wallet_detail_spend_title', 'Gift sent'),
      'PURCHASE_EARN' || 'REWARD_EARN' => strings.ui(
          'ui_wallet_detail_earning_title',
          'Gift earnings',
        ),
      _ => strings.ui('ui_wallet_coin_entry', 'Coin adjustment'),
    };

    return Scaffold(
      appBar: KyronAppBar(
          leading: IconButton(
              icon: const Icon(Iconsax.arrow_left_copy),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.maybePop(context)),
          title: Text(label)),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(SpacingTokens.space16),
          children: [
            WalletReceipt(
              amount:
                  '${row.amount > 0 ? '+' : ''}${NumberFormat.decimalPattern(locale).format(row.amount)}',
              caption: DateFormat.yMMMd(locale)
                  .add_jm()
                  .format(row.purchaseTime ?? row.time),
              reference:
                  row.adjustmentId ?? row.orderId ?? row.giftId ?? row.id,
              referenceLabel: row.adjustmentId != null
                  ? strings.ui(
                      'ui_wallet_notice_reference', 'Adjustment reference')
                  : row.orderId != null
                      ? strings.ui('ui_wallet_play_order', 'Google Play order')
                      : row.giftId != null
                          ? strings.ui('ui_wallet_detail_gift', 'Gift')
                          : null,
              fields: [
                if (row.productId != null)
                  ReceiptField(
                    label: strings.ui('ui_wallet_detail_product', 'Product'),
                    value: row.productId!,
                  ),
                if (row.quantity != null)
                  ReceiptField(
                    label: strings.ui('ui_wallet_detail_quantity', 'Quantity'),
                    value: NumberFormat.decimalPattern(locale)
                        .format(row.quantity),
                  ),
                if (row.totalNanos != null && row.currency != null)
                  ReceiptField(
                    label: strings.ui(
                      'ui_wallet_detail_total',
                      'Total charged (incl. tax)',
                    ),
                    value: _money(row.totalNanos!, row.currency!, locale),
                  ),
                if (row.orderId != null && row.adjustmentId != null)
                  ReceiptField(
                    label:
                        strings.ui('ui_wallet_play_order', 'Google Play order'),
                    value: row.orderId!,
                  ),
                if (row.purchaseStatus != null)
                  ReceiptField(
                    label:
                        strings.ui('ui_wallet_detail_status', 'Order status'),
                    value: switch (row.purchaseStatus!) {
                      'CONSUMED' => strings.ui(
                          'ui_wallet_detail_status_consumed',
                          'Completed',
                        ),
                      'REFUNDED' => strings.ui(
                          'ui_wallet_detail_status_refunded',
                          'Refunded',
                        ),
                      'VOIDED' => strings.ui(
                          'ui_wallet_detail_status_voided',
                          'Cancelled',
                        ),
                      _ => strings.ui(
                          'ui_wallet_detail_status_verified',
                          'Verified',
                        ),
                    },
                  ),
                if (row.verifiedRefundCoins != null)
                  ReceiptField(
                    label: strings
                        .ui('ui_wallet_verified_refund',
                            r'Verified refund: $coins')
                        .replaceAll(r'$coins', '')
                        .trim()
                        .replaceFirst(RegExp(r'[:：]$'), ''),
                    value: NumberFormat.decimalPattern(
                      locale,
                    ).format(row.verifiedRefundCoins!),
                  ),
                if (row.giftId != null &&
                    (row.adjustmentId != null || row.orderId != null))
                  ReceiptField(
                      label: strings.ui('ui_wallet_detail_gift', 'Gift'),
                      value: row.giftId!),
              ],
            ),
            const SizedBox(height: SpacingTokens.space20),
            if (row.kind == 'PURCHASE_GRANT') ...[
              _RefundPolicy(refundable: row.refundable == true),
              if (row.refundable == true) ...[
                const SizedBox(height: SpacingTokens.space12),
                ActionButton(
                  label: strings.ui(
                    'ui_wallet_detail_refund_button',
                    'Request a refund on Google Play',
                  ),
                  kind: ActionButtonKind.primary,
                  onPressed: () async {
                    final opened = await AppBrowser.leave(
                      Uri.parse(
                        WalletTransactionDetailScreen._playOrderHistory,
                      ),
                    );
                    if (context.mounted && !opened) {
                      Toast.show(
                        context,
                        strings.ui(
                          'ui_wallet_detail_refund_failed',
                          'No app on this device opened Google Play.',
                        ),
                      );
                    }
                  },
                ),
              ],
            ] else if (isAdjustment) ...[
              if (row.kind == 'RECOVERY')
                Padding(
                  padding: const EdgeInsets.all(SpacingTokens.space16),
                  child: Text(
                    strings.ui(
                      'ui_wallet_detail_recovery_explainer',
                      'A verified refund from Google Play. The coins this purchase added were removed from the wallet; the money is returned by Google Play, not by Kyron.',
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.6),
                        ),
                  ),
                ),
              ActionButton(
                label: strings.contactSupport,
                kind: ActionButtonKind.outlined,
                onPressed: () =>
                    Navigator.pushNamed(context, Routes.settingsContactSupport),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The buyer-paid total, from 10^-9 currency units to the currency's own
  /// minor unit, so 6000000000 nanos of GHS prints as "GHS 6.00".
  static String _money(String nanos, String currency, String locale) {
    var cents =
        (BigInt.parse(nanos) + BigInt.from(5000000)) ~/ BigInt.from(10000000);
    final sign = cents < BigInt.zero ? '-' : '';
    if (cents < BigInt.zero) cents = -cents;
    final whole = (cents ~/ BigInt.from(100)).toInt();
    final minor = (cents % BigInt.from(100)).toInt().toString().padLeft(2, '0');
    return '$sign$currency ${NumberFormat.decimalPattern(locale).format(whole)}.$minor';
  }
}

/// The refund policy, on a purchase: coins go to one account, so any use of
/// the account's coins after the purchase ends its eligibility.
class _RefundPolicy extends StatelessWidget {
  const _RefundPolicy({required this.refundable});

  final bool refundable;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(SpacingTokens.space12),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(RadiusTokens.radiusMd),
      ),
      child: Text(
        refundable
            ? strings.ui(
                'ui_wallet_detail_refund_eligible',
                'Refunds are handled by Google Play. This order is still refundable because none of this account\'s coins have been used since the purchase.',
              )
            : strings.ui(
                'ui_wallet_detail_refund_ineligible',
                'This order is no longer refundable: coins from this account have been used since the purchase, or the refund was already taken.',
              ),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
