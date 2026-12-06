// lib/screens/wallet_transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../models/gift.dart';
import '../providers/auth_provider.dart';
import '../providers/gifts_provider.dart';
import '../widgets/kyron_app_bar.dart';
import '../widgets/post_action_colors.dart';
import 'wallet_transaction_detail_screen.dart';

/// Which wallet row a notification wants opened: the history is matched
/// against whichever of these names the row carries, and the matching row's
/// detail screen opens on top of the list.
class WalletTransactionFocus {
  final String? orderId;
  final String? purchaseId;
  final String? adjustmentId;

  const WalletTransactionFocus(
      {this.orderId, this.purchaseId, this.adjustmentId});
}

class WalletTransactionsScreen extends ConsumerStatefulWidget {
  const WalletTransactionsScreen({this.userId, this.focus, super.key});

  /// Whose wallet it is. Null when opened by name, where the signed-in
  /// account's own is the only one there is.
  final String? userId;
  final WalletTransactionFocus? focus;
  @override
  ConsumerState<WalletTransactionsScreen> createState() => _TransactionsState();
}

class _TransactionsState extends ConsumerState<WalletTransactionsScreen> {
  late var entries = ref.read(giftsRepositoryProvider).transactions();
  bool _focusOpened = false;

  Future<void> _refresh() async {
    setState(() {
      entries = ref.read(giftsRepositoryProvider).transactions();
    });
    await entries;
  }

  void _openFocusIfPresent(List<WalletTransaction> rows) {
    final focus = widget.focus;
    if (focus == null || _focusOpened || !mounted) return;
    for (final row in rows) {
      final matches =
          (focus.purchaseId != null && row.purchaseId == focus.purchaseId) ||
              (focus.orderId != null && row.orderId == focus.orderId) ||
              (focus.adjustmentId != null &&
                  row.adjustmentId == focus.adjustmentId);
      if (matches) {
        _focusOpened = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => WalletTransactionDetailScreen(row: row),
            ),
          );
        });
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final format = NumberFormat.decimalPattern(locale);
    final current = ref.watch(currentAuthUserProvider)?.id;
    final viewing = widget.userId ?? current;
    return Scaffold(
      appBar: KyronAppBar(
        title: Text(strings.ui('ui_wallet_transactions', 'Transactions')),
      ),
      body: current == null || viewing == null || current != viewing
          ? Center(child: Text(strings.signInToKyron))
          : FutureBuilder(
              future: entries,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done)
                  return const Center(child: CircularProgressIndicator());
                if (snapshot.hasError || !snapshot.hasData)
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.6,
                          child: Center(
                            child: TextButton(
                              onPressed: _refresh,
                              child: Text(strings.retry),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                final rows = snapshot.data!;
                _openFocusIfPresent(rows);
                if (rows.isEmpty)
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.6,
                          child: Center(
                            child: Text(
                              strings.ui(
                                'ui_wallet_transactions_empty',
                                'No coin transactions yet.',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      ListTile(
                        title: Text(
                          strings.ui(
                            'ui_wallet_transactions_recent',
                            'Latest 50 transactions',
                          ),
                        ),
                      ),
                      for (final row in rows)
                        ListTile(
                          leading: row.kind == 'RECOVERY' || row.amount < 0
                              ? const Icon(
                                  Iconsax.minus_cirlce_copy,
                                  color: PostActionColors.like,
                                )
                              : row.kind == 'PURCHASE_GRANT'
                                  ? const Icon(
                                      Iconsax.coin_1,
                                      color: PostActionColors.repost,
                                    )
                                  : null,
                          title: Text(switch (row.kind) {
                            'PURCHASE_GRANT' => strings.ui(
                                'ui_wallet_purchased_coins',
                                'Purchased coins',
                              ),
                            'PURCHASE_SPEND' => strings.ui(
                                'ui_wallet_purchase_debit',
                                'Purchased coin debit',
                              ),
                            'REWARD_GRANT' => strings.ui(
                                'ui_wallet_reward_coins',
                                'Reward coins',
                              ),
                            'REWARD_SPEND' || 'SPEND' => strings.ui(
                                'ui_wallet_gift_spend',
                                'Gift sent',
                              ),
                            'GRANT' => strings.ui(
                                'ui_wallet_legacy_complimentary_coins',
                                'Legacy complimentary coins',
                              ),
                            'EARN' ||
                            'PURCHASE_EARN' ||
                            'REWARD_EARN' ||
                            'PROMOTIONAL_EARN' =>
                              strings.ui(
                                'ui_wallet_gift_earning',
                                'Gift earnings',
                              ),
                            'RECOVERY' => strings.ui(
                                'ui_wallet_list_refund',
                                'Refund \u2014 coins removed',
                              ),
                            'CORRECTION' => strings.ui(
                                'ui_wallet_list_correction',
                                'Coins restored',
                              ),
                            _ => strings.ui(
                                'ui_wallet_coin_entry',
                                'Coin adjustment',
                              ),
                          }),
                          subtitle: Text(switch ((row.kind, row.orderId)) {
                            ('PURCHASE_GRANT', final order?) => order,
                            ('RECOVERY' || 'CORRECTION', final order?) =>
                              order ??
                                  strings.ui(
                                    'ui_wallet_list_wallet_adjustment',
                                    'Wallet adjustment',
                                  ),
                            _ => DateFormat.yMMMd(
                                locale,
                              ).add_jm().format(row.time),
                          }),
                          trailing: Text(
                            '${row.amount > 0 ? '+' : ''}${format.format(row.amount)}',
                            style: TextStyle(
                              color: row.amount < 0
                                  ? PostActionColors.like
                                  : PostActionColors.repost,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  WalletTransactionDetailScreen(row: row),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
