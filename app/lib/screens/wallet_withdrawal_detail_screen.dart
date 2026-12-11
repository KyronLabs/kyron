// lib/screens/wallet_withdrawal_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import '../models/payout.dart';
import '../providers/payouts_provider.dart';
import '../widgets/hairline.dart';
import '../widgets/kyron_app_bar.dart';

/// Where one withdrawal request stands: the coins it reserved, the money it
/// asked for, the destination our team recorded, and how the payout went.
class WalletWithdrawalDetailScreen extends ConsumerStatefulWidget {
  const WalletWithdrawalDetailScreen({required this.withdrawal, super.key});

  final CreatorWithdrawal withdrawal;

  @override
  ConsumerState<WalletWithdrawalDetailScreen> createState() =>
      _WalletWithdrawalDetailScreenState();
}

class _WalletWithdrawalDetailScreenState
    extends ConsumerState<WalletWithdrawalDetailScreen> {
  late CreatorWithdrawal _withdrawal = widget.withdrawal;

  Future<void> _refresh() async {
    final rows = await ref.read(payoutsRepositoryProvider).withdrawals();
    if (!mounted) return;
    for (final row in rows) {
      if (row.id == _withdrawal.id) {
        setState(() => _withdrawal = row);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;
    final withdrawal = _withdrawal;
    final fiat = NumberFormat.simpleCurrency(
      locale: locale,
      name: withdrawal.currency,
      decimalDigits: 2,
    ).format(int.parse(withdrawal.fiatAmountMinor) / 100);
    final unsuccessful =
        withdrawal.status == 'FAILED' || withdrawal.status == 'REVERSED';
    final destination = withdrawal.destination;
    return Scaffold(
      appBar: KyronAppBar(
        title: Text(
          strings.ui('ui_wallet_withdrawal_request', 'Withdrawal request'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(SpacingTokens.space16),
          children: [
            Text(
              NumberFormat.decimalPattern(locale).format(withdrawal.coinAmount),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: SpacingTokens.space4),
            Text(
              '≈ $fiat',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
            ),
            const Hairline(),
            _Row(
              label: strings.ui('ui_wallet_withdrawal_status', 'Status'),
              value: _statusLabel(strings, withdrawal.status),
            ),
            if (destination != null)
              _Row(
                label: strings.ui(
                  'ui_wallet_withdrawal_destination',
                  'Destination',
                ),
                value: destination.label,
              ),
            _Row(
              label: strings.ui('ui_wallet_withdrawal_requested', 'Requested'),
              value: DateFormat.yMMMd(locale)
                  .add_jm()
                  .format(withdrawal.requestedAt),
            ),
            if (withdrawal.completedAt != null)
              _Row(
                label: strings.ui(
                  'ui_wallet_withdrawal_completed',
                  'Completed',
                ),
                value: DateFormat.yMMMd(locale)
                    .add_jm()
                    .format(withdrawal.completedAt!),
              ),
            if (unsuccessful && withdrawal.failureCode != null)
              _Row(
                label: strings.ui(
                  'ui_payouts_failed_reason',
                  'Did not go through',
                ),
                value: withdrawal.failureCode!,
              ),
            _Row(
              label: strings.ui('ui_wallet_withdrawal_reference', 'Reference'),
              value: withdrawal.id,
              copyable: true,
            ),
            if (withdrawal.attempts.isNotEmpty) ...[
              const Hairline(),
              Text(
                strings.ui('ui_wallet_withdrawal_attempts', 'Payout attempts'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              for (final attempt in withdrawal.attempts)
                _AttemptRow(attempt: attempt, locale: locale),
            ],
            const Hairline(),
            Text(
              strings.ui(
                'ui_payouts_request_notice',
                'Coins are reserved immediately and the transfer is paid '
                    'out automatically.',
              ),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.copyable = false});

  final String label;
  final String value;
  final bool copyable;

  @override
  Widget build(BuildContext context) {
    final body = SelectableText(
      value,
      style: Theme.of(context).textTheme.bodyMedium,
      maxLines: 2,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpacingTokens.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
          ),
          const SizedBox(height: SpacingTokens.space2),
          body,
        ],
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
    'CANCELLED' => strings.ui('ui_payouts_status_cancelled', 'Cancelled'),
    'REVERSED' => strings.ui('ui_payouts_status_reversed', 'Reversed'),
    'UNDER_REVIEW' =>
      strings.ui('ui_payouts_status_under_review', 'Under review'),
    _ => strings.ui('ui_payouts_status_requested', 'Requested'),
  };
}

class _AttemptRow extends StatelessWidget {
  const _AttemptRow({required this.attempt, required this.locale});

  final PayoutAttempt attempt;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final failed = attempt.status == 'FAILED';
    final submitted = attempt.submittedAt;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        failed ? Iconsax.close_circle_copy : Iconsax.tick_circle_copy,
        color: failed ? scheme.error : scheme.primary,
      ),
      title: Text(_attemptLabel(strings, attempt.status)),
      subtitle: submitted == null
          ? null
          : Text(DateFormat.yMMMd(locale).add_jm().format(submitted)),
    );
  }
}

String _attemptLabel(AppLocalizations strings, String status) {
  return switch (status) {
    'SUCCEEDED' => strings.ui('ui_payouts_status_paid', 'Paid'),
    'FAILED' => strings.ui('ui_payouts_status_failed', 'Failed'),
    'UNKNOWN' => strings.ui('ui_payouts_status_checking', 'Checking'),
    _ => strings.ui('ui_payouts_status_processing', 'Processing'),
  };
}
