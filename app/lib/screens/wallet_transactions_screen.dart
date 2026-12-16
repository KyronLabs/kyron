// lib/screens/wallet_transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../models/gift.dart';
import '../models/payout.dart';
import '../providers/auth_provider.dart';
import '../providers/gifts_provider.dart';
import '../providers/payouts_provider.dart';
import '../widgets/kyron_app_bar.dart';
import '../widgets/post_action_colors.dart';
import 'wallet_transaction_detail_screen.dart';
import 'wallet_withdrawal_detail_screen.dart';

/// Which wallet row a notification wants opened: the history is matched
/// against whichever of these names the row carries, and the matching row's
/// detail screen opens on top of the list.
class WalletTransactionFocus {
  final String? orderId;
  final String? purchaseId;
  final String? adjustmentId;
  final String? withdrawalId;

  const WalletTransactionFocus(
      {this.orderId, this.purchaseId, this.adjustmentId, this.withdrawalId});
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
  late Future<_WalletHistory> _history = _fetchAll();
  bool _focusOpened = false;

  Future<_WalletHistory> _fetchAll() async {
    final results = await Future.wait<Object?>([
      ref.read(giftsRepositoryProvider).transactions(),
      _withdrawalsSafe(),
    ]);
    return _WalletHistory(
      rows: results[0] as List<WalletTransaction>,
      withdrawals: results[1] as List<CreatorWithdrawal>,
    );
  }

  /// A broken payouts feed must not hide the coin history with it.
  Future<List<CreatorWithdrawal>> _withdrawalsSafe() async {
    try {
      return await ref.read(payoutsRepositoryProvider).withdrawals();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _history = _fetchAll();
    });
    await _history;
  }

  void _openFocusIfPresent(_WalletHistory history) {
    final focus = widget.focus;
    if (focus == null || _focusOpened || !mounted) return;
    if (focus.withdrawalId != null) {
      for (final withdrawal in history.withdrawals) {
        if (withdrawal.id == focus.withdrawalId) {
          _focusOpened = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    WalletWithdrawalDetailScreen(withdrawal: withdrawal),
              ),
            );
          });
          return;
        }
      }
    }
    for (final row in history.rows) {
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
    final current = ref.watch(currentAuthUserProvider)?.id;
    final viewing = widget.userId ?? current;
    return Scaffold(
      appBar: KyronAppBar(
        title: Text(strings.ui('ui_wallet_transactions', 'Transactions')),
      ),
      body: current == null || viewing == null || current != viewing
          ? Center(child: Text(strings.signInToKyron))
          : FutureBuilder(
              future: _history,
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
                final history = snapshot.data!;
                _openFocusIfPresent(history);
                if (history.rows.isEmpty && history.withdrawals.isEmpty)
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
                      for (final entry in _mergedHistory(history))
                        if (entry.row != null)
                          _LedgerRow(row: entry.row!)
                        else
                          _WithdrawalRow(withdrawal: entry.withdrawal!),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// One loaded frame of the history: the coin ledger and the creator's
/// withdrawal requests beside it.
class _WalletHistory {
  final List<WalletTransaction> rows;
  final List<CreatorWithdrawal> withdrawals;

  const _WalletHistory({required this.rows, required this.withdrawals});
}

/// One chronological row of the merged history.
class _Entry {
  const _Entry(this.row) : withdrawal = null;
  const _Entry.withdrawal(this.withdrawal) : row = null;

  final WalletTransaction? row;
  final CreatorWithdrawal? withdrawal;

  DateTime get time => row?.time ?? withdrawal!.requestedAt;
}

List<_Entry> _mergedHistory(_WalletHistory history) {
  final entries = [
    for (final row in history.rows) _Entry(row),
    for (final withdrawal in history.withdrawals) _Entry.withdrawal(withdrawal),
  ]..sort((a, b) => b.time.compareTo(a.time));
  return entries;
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({required this.row});

  final WalletTransaction row;

  static const _earningKinds = <String>{
    'EARN',
    'PURCHASE_EARN',
    'REWARD_EARN',
    'PROMOTIONAL_EARN',
  };

  static bool _isGiftEarning(String kind) => _earningKinds.contains(kind);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final format = NumberFormat.decimalPattern(locale);
    return ListTile(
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
              : _isGiftEarning(row.kind)
                  ? Image.asset(
                      'assets/gifts/coin_pack_100.png',
                      width: 24,
                      height: 24,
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
        ('RECOVERY' || 'CORRECTION', final order?) => order ??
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
          color:
              row.amount < 0 ? PostActionColors.like : PostActionColors.repost,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => WalletTransactionDetailScreen(row: row),
        ),
      ),
    );
  }
}

class _WithdrawalRow extends StatelessWidget {
  const _WithdrawalRow({required this.withdrawal});

  final CreatorWithdrawal withdrawal;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final fiat = NumberFormat.simpleCurrency(
      locale: locale,
      name: withdrawal.currency,
      decimalDigits: 2,
    ).format(int.parse(withdrawal.fiatAmountMinor) / 100);
    final failed = withdrawal.status == 'FAILED';
    final lines = <String>[
      DateFormat.yMMMd(locale).add_jm().format(withdrawal.requestedAt),
      '≈ $fiat',
    ];
    return ListTile(
      leading: Icon(
        failed ? Iconsax.close_circle_copy : Iconsax.send_2_copy,
        color: failed ? PostActionColors.like : PostActionColors.repost,
      ),
      title: Text(
        strings.ui('ui_wallet_withdrawal_request', 'Withdrawal request'),
      ),
      subtitle: Text(lines.join(' · ')),
      trailing: Text(
        _statusLabel(strings, withdrawal.status),
        style: TextStyle(
          color: failed ? PostActionColors.like : PostActionColors.repost,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => WalletWithdrawalDetailScreen(withdrawal: withdrawal),
        ),
      ),
    );
  }
}

String _statusLabel(AppLocalizations strings, String status) {
  return switch (status) {
    'PAID' => strings.ui('ui_payouts_status_paid', 'Paid'),
    'FAILED' => strings.ui('ui_payouts_status_failed', 'Failed'),
    'PROCESSING' => strings.ui('ui_payouts_status_processing', 'Processing'),
    'APPROVED' => strings.ui('ui_payouts_status_approved', 'Approved'),
    'UNDER_REVIEW' =>
      strings.ui('ui_payouts_status_under_review', 'Under review'),
    _ => strings.ui('ui_payouts_status_requested', 'Requested'),
  };
}
