// lib/screens/payouts_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import '../models/gift.dart';
import '../models/payout.dart';
import '../providers/gifts_provider.dart';
import '../providers/payouts_provider.dart';
import '../repositories/payouts_repository.dart';
import '../utils/api_error_message.dart';
import '../widgets/action_button.dart';
import '../widgets/app_sheet.dart';
import '../widgets/hairline.dart';
import '../widgets/kyron_app_bar.dart';

/// The creator's payout surface: what is available to withdraw, asking for a
/// withdrawal, and where past requests ended up. Deliberately one screen.
class PayoutsScreen extends ConsumerStatefulWidget {
  const PayoutsScreen({super.key});

  @override
  ConsumerState<PayoutsScreen> createState() => _PayoutsScreenState();
}

class _PayoutsScreenState extends ConsumerState<PayoutsScreen> {
  late Future<_PayoutsData> _load = _fetchAll();

  Future<_PayoutsData> _fetchAll() async {
    final results = await Future.wait<Object?>([
      _walletSafe(),
      ref.read(payoutsRepositoryProvider).destinations(),
      ref.read(payoutsRepositoryProvider).withdrawals(),
    ]);
    final wallet = results[0] as GiftWallet?;
    _WithdrawalBalance? balance;
    if (wallet != null) {
      balance = _WithdrawalBalance(
        available: wallet.availableEarned ?? wallet.withdrawableEarned,
        isExact: wallet.availableEarned != null,
      );
    }
    return _PayoutsData(
      balance: balance,
      destinations: results[1] as List<PayoutDestination>,
      withdrawals: results[2] as List<CreatorWithdrawal>,
    );
  }

  /// A broken wallet balance must not hide the withdrawal history with it.
  Future<GiftWallet?> _walletSafe() async {
    try {
      return await ref.read(giftsRepositoryProvider).wallet();
    } catch (_) {
      return null;
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _load = _fetchAll();
    });
    await _load;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: KyronAppBar(
        title: Text(strings.ui('ui_payouts_title', 'Payouts')),
      ),
      body: FutureBuilder(
        future: _load,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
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
          }
          final data = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: _PayoutsList(
              balance: data.balance,
              destinations: data.destinations,
              withdrawals: data.withdrawals,
              onRefresh: _refresh,
            ),
          );
        },
      ),
    );
  }
}

/// What the creator can ask for, and whether the number is exact.
class _WithdrawalBalance {
  final int available;
  final bool isExact;

  const _WithdrawalBalance({required this.available, required this.isExact});
}

/// One loaded frame of the payouts screen.
class _PayoutsData {
  final _WithdrawalBalance? balance;
  final List<PayoutDestination> destinations;
  final List<CreatorWithdrawal> withdrawals;

  const _PayoutsData({
    required this.balance,
    required this.destinations,
    required this.withdrawals,
  });
}

class _PayoutsList extends StatelessWidget {
  const _PayoutsList({
    required this.balance,
    required this.destinations,
    required this.withdrawals,
    required this.onRefresh,
  });

  final _WithdrawalBalance? balance;
  final List<PayoutDestination> destinations;
  final List<CreatorWithdrawal> withdrawals;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final activeDestinations =
        destinations.where((d) => d.status == 'ACTIVE').toList();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.all(SpacingTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.ui(
                  'ui_payouts_available',
                  'Available to withdraw',
                ),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: SpacingTokens.space4),
              Text(
                balance == null
                    ? strings.ui(
                        'ui_payouts_balance_unavailable',
                        'Unavailable right now',
                      )
                    : _coins(context, balance!.available),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (balance != null && !balance!.isExact) ...[
                const SizedBox(height: SpacingTokens.space4),
                Text(
                  strings.ui(
                    'ui_payouts_balance_preliminary',
                    'Before payout holds and reviews',
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: SpacingTokens.space12),
              ActionButton(
                label: strings.ui(
                  'ui_payouts_request',
                  'Request a withdrawal',
                ),
                icon: Iconsax.send_2_copy,
                onPressed:
                    activeDestinations.isEmpty ? null : () => _request(context),
              ),
              if (activeDestinations.isEmpty) ...[
                const SizedBox(height: SpacingTokens.space8),
                Text(
                  strings.ui(
                    'ui_payouts_no_destination',
                    'A payout destination is set up with our team before '
                    'withdrawals can be requested.',
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        const Hairline(),
        ListTile(
          title: Text(
            strings.ui('ui_payouts_history', 'Withdrawal requests'),
          ),
        ),
        if (withdrawals.isEmpty)
          Padding(
            padding: const EdgeInsets.all(SpacingTokens.space16),
            child: Text(
              strings.ui(
                'ui_payouts_history_empty',
                'No withdrawal requests yet.',
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          for (final withdrawal in withdrawals)
            _WithdrawalTile(withdrawal: withdrawal),
        const SizedBox(height: SpacingTokens.space16),
      ],
    );
  }

  void _request(BuildContext context) {
    showAppSheet<void>(
      context: context,
      builder: (context) => _RequestWithdrawalSheet(
        destinations: destinations
            .where((d) => d.status == 'ACTIVE')
            .toList(growable: false),
        onRequested: onRefresh,
      ),
    );
  }
}

String _coins(BuildContext context, int count) {
  final strings = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final numbers = NumberFormat.decimalPattern(locale);
  if (count == 1) return strings.ui('ui_gift_one_coin', '1 coin');
  return strings
      .ui('ui_gift_coins', r'$count coins')
      .replaceAll(r'$count', numbers.format(count));
}

class _WithdrawalTile extends StatelessWidget {
  const _WithdrawalTile({required this.withdrawal});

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
    final theme = Theme.of(context);
    final failed = withdrawal.status == 'FAILED';
    final lines = <String>[
      DateFormat.yMMMd(locale).add_Hm().format(withdrawal.requestedAt),
      '≈ $fiat ${strings.ui('ui_payouts_requested', 'requested')}',
    ];
    if (failed && withdrawal.failureCode != null) {
      lines.add(
        '${strings.ui('ui_payouts_failed_reason', 'Did not go through')}'
        ' (${withdrawal.failureCode})',
      );
    }
    return ListTile(
      leading: Icon(
        failed ? Iconsax.close_circle_copy : Iconsax.tick_circle_copy,
        color: failed ? theme.colorScheme.error : theme.colorScheme.primary,
      ),
      title: Text(_coins(context, withdrawal.coinAmount)),
      subtitle: Text(lines.join(' · ')),
      trailing: _StatusChip(status: withdrawal.status),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    String label;
    Color color;
    if (status == 'PAID') {
      label = strings.ui('ui_payouts_status_paid', 'Paid');
      color = scheme.primary;
    } else if (status == 'FAILED') {
      label = strings.ui('ui_payouts_status_failed', 'Failed');
      color = scheme.error;
    } else if (status == 'PROCESSING' || status == 'APPROVED') {
      label = status == 'PROCESSING'
          ? strings.ui('ui_payouts_status_processing', 'Processing')
          : strings.ui('ui_payouts_status_approved', 'Approved');
      color = scheme.tertiary;
    } else if (status == 'UNDER_REVIEW') {
      label = strings.ui('ui_payouts_status_under_review', 'Under review');
      color = scheme.secondary;
    } else {
      label = strings.ui('ui_payouts_status_requested', 'Requested');
      color = scheme.secondary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _RequestWithdrawalSheet extends ConsumerStatefulWidget {
  const _RequestWithdrawalSheet({
    required this.destinations,
    required this.onRequested,
  });

  final List<PayoutDestination> destinations;
  final Future<void> Function() onRequested;

  @override
  ConsumerState<_RequestWithdrawalSheet> createState() =>
      _RequestWithdrawalSheetState();
}

class _RequestWithdrawalSheetState
    extends ConsumerState<_RequestWithdrawalSheet> {
  final _amount = TextEditingController();
  String? _destinationId;
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final destinationId = _destinationId ?? widget.destinations.first.id;
    final amount = int.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      _say(context, AppLocalizations.of(context).ui(
        'ui_payouts_invalid_amount',
        'Enter how many coins to withdraw.',
      ));
      return;
    }
    setState(() {
      _busy = true;
    });
    try {
      await ref.read(payoutsRepositoryProvider).request(
            destinationId: destinationId,
            coinAmount: amount,
            idempotencyKey: PayoutsRepository.newIdempotencyKey(),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      await widget.onRequested();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
      });
      _say(
        context,
        describeApiError(error, sessionIsLive: true),
      );
    }
  }

  void _say(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(SpacingTokens.space20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.ui('ui_payouts_request_title', 'Request a withdrawal'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: SpacingTokens.space12),
            if (widget.destinations.isEmpty)
              Text(
                strings.ui(
                  'ui_payouts_no_destination',
                  'A payout destination is set up with our team before '
                  'withdrawals can be requested.',
                ),
              )
            else ...[
              for (final destination in widget.destinations)
                RadioListTile<String>(
                  value: destination.id,
                  groupValue:
                      _destinationId ?? widget.destinations.first.id,
                  onChanged: (value) => setState(() {
                    _destinationId = value;
                  }),
                  title: Text(destination.label),
                  subtitle: Text(
                    '${destination.providerCode} · ${destination.currency}',
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              TextField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.ui(
                    'ui_payouts_amount_label',
                    'Coins to withdraw',
                  ),
                ),
              ),
              const SizedBox(height: SpacingTokens.space12),
              Text(
                strings.ui(
                  'ui_payouts_request_notice',
                  'A withdrawal reserves the coins immediately and is '
                  'reviewed by our team before the bank transfer.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: SpacingTokens.space12),
              ActionButton(
                label: strings.ui('ui_payouts_submit', 'Submit request'),
                expand: true,
                busy: _busy,
                onPressed: _busy ? null : _submit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
