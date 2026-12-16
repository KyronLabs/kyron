// lib/screens/payouts_screen.dart
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../services/app_browser.dart';
import '../widgets/toast.dart';
import 'wallet_withdrawal_detail_screen.dart';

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

  /// Opens the provider's hosted payout destination page. The creator gives
  /// their bank or wallet details there; when the page closes, the list is
  /// refreshed so an approved destination appears without a restart.
  Future<void> _addPayoutMethod(BuildContext context) async {
    try {
      final repository = ref.read(payoutsRepositoryProvider);
      final countries = await repository.supportedPayoutCountries();
      if (!context.mounted) return;
      // One corridor answers itself; several are the creator's choice, with
      // the device's region only prefilling it. An empty list is left to the
      // server, which refuses with the reason it knows.
      final country = countries.length == 1
          ? countries.single
          : countries.isEmpty
              ? _deviceCountry()
              : await _chooseCountry(context, countries);
      if (country == null || !context.mounted) return;
      final setup =
          await repository.startPayoutMethodSetup(countryCode: country);
      if (!context.mounted) return;
      // The link runs out in minutes, so it is followed the moment it is
      // minted; when the hosted page is left, the list is refreshed so an
      // approved destination appears without a restart.
      await AppBrowser.openHostedFlow(context, setup.url);
      if (mounted) await _refresh();
    } catch (error) {
      if (!context.mounted) return;
      Toast.show(context, describeApiError(error, sessionIsLive: true));
    }
  }

  /// Asks which country the payout method will live in. The device's region
  /// only preselects; the choice stays the creator's.
  Future<String?> _chooseCountry(
    BuildContext context,
    List<String> countries,
  ) {
    final prefill = _deviceCountry();
    return showAppSheet<String>(
      context: context,
      // A list long enough to need scrolling cannot be shown under the
      // sheet's default height cap.
      isScrollControlled: true,
      builder: (context) => _PayoutCountrySheet(
        countries: countries,
        preselected: countries.contains(prefill) ? prefill : countries.first,
      ),
    );
  }

  /// The country the hosted page asks about, from the device locale; a
  /// locale that names none falls back to the corridor Kyron actually
  /// serves.
  String _deviceCountry() {
    final parts = Platform.localeName.split('_');
    final country = parts.length > 1 ? parts.last.trim() : '';
    return RegExp(r'^[A-Za-z]{2}$').hasMatch(country)
        ? country.toUpperCase()
        : 'GH';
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
              onRefresh: _refresh,
              onAddPayoutMethod: () => _addPayoutMethod(context),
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

  const _PayoutsData({
    required this.balance,
    required this.destinations,
  });
}

class _PayoutsList extends StatelessWidget {
  const _PayoutsList({
    required this.balance,
    required this.destinations,
    required this.onRefresh,
    required this.onAddPayoutMethod,
  });

  final _WithdrawalBalance? balance;
  final List<PayoutDestination> destinations;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddPayoutMethod;

  /// The distinct places a payout can go: one per provider and currency,
  /// the newest active destination winning, so re-recorded accounts do not
  /// stack up as identical rows. Destinations the creator recorded through
  /// the provider's hosted page are verified by the provider but cannot be
  /// paid yet, so they never offer themselves as withdrawal targets.
  List<PayoutDestination> _activeDestinations() {
    final active = destinations
        .where((d) => d.status == 'ACTIVE' && !d.selfRecorded)
        .toList();
    active.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final chosen = <String, PayoutDestination>{};
    for (final destination in active) {
      chosen.putIfAbsent(
        '${destination.providerCode} · ${destination.currency}',
        () => destination,
      );
    }
    final options = chosen.values.toList();
    options.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return options;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final activeDestinations = _activeDestinations();
    final unavailable = strings.ui(
      'ui_payouts_balance_unavailable',
      'Unavailable right now',
    );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.all(SpacingTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.ui('ui_payouts_available', 'Available to withdraw'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: SpacingTokens.space4),
              Text(
                balance == null
                    ? unavailable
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
              const SizedBox(height: SpacingTokens.space8),
              ActionButton(
                label: strings.ui(
                  'ui_payouts_add_method',
                  'Add payout method',
                ),
                icon: Iconsax.add_circle_copy,
                kind: ActionButtonKind.tonal,
                onPressed: onAddPayoutMethod,
              ),
            ],
          ),
        ),
        const Hairline(),
        Padding(
          padding: const EdgeInsets.all(SpacingTokens.space16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Iconsax.tick_circle_copy,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: SpacingTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.ui(
                        'ui_payouts_automatic_title',
                        'Withdrawals run themselves',
                      ),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: SpacingTokens.space4),
                    Text(
                      strings.ui(
                        'ui_payouts_automatic_body',
                        'A request is priced, approved and paid out '
                            'automatically. Every withdrawal shows up in '
                            "your Wallet's Transactions list.",
                      ),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: SpacingTokens.space16),
      ],
    );
  }

  void _request(BuildContext context) {
    showAppSheet<void>(
      context: context,
      // The amount field sits above a keyboard that would otherwise
      // cover the sheet's lower half.
      isScrollControlled: true,
      builder: (context) => _RequestWithdrawalSheet(
        destinations: _activeDestinations(),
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

/// Which country the payout method will live in. A short list today; the
/// point is that the answer is given, not read off the device.
class _PayoutCountrySheet extends StatelessWidget {
  const _PayoutCountrySheet({
    required this.countries,
    required this.preselected,
  });

  final List<String> countries;
  final String preselected;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SpacingTokens.space16,
            SpacingTokens.space16,
            SpacingTokens.space16,
            SpacingTokens.space4,
          ),
          child: Text(
            strings.ui(
              'ui_payouts_country_title',
              'Choose your payout country',
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final country in countries)
                ListTile(
                  title: Text(country),
                  trailing: country == preselected
                      ? Icon(
                          Iconsax.tick_circle_copy,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(country),
                ),
            ],
          ),
        ),
        const SizedBox(height: SpacingTokens.space8),
      ],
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

  Timer? _quoteTimer;

  /// The latest priced estimate, and the destination/amount it was priced
  /// for. A slower answer for an older ask must not overwrite the newer one,
  /// so every fetch carries its stamp and only a current one is shown.
  WithdrawalQuote? _quote;
  bool _quoteFailed = false;
  String _quoteStamp = '';

  @override
  void initState() {
    super.initState();
    _amount.addListener(_scheduleQuote);
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    _amount.dispose();
    super.dispose();
  }

  /// Prices the withdrawal while the reader chooses, so the payout amount,
  /// fees included, is on the sheet before they commit. Nothing here
  /// reserves anything: the request is priced again when it is submitted.
  void _scheduleQuote() {
    final destinationId = _destinationId ?? widget.destinations.first.id;
    final amount = int.tryParse(_amount.text.trim());
    _quoteTimer?.cancel();
    if (amount == null || amount <= 0) {
      setState(() {
        _quote = null;
        _quoteFailed = false;
        _quoteStamp = '';
      });
      return;
    }
    final stamp = '$destinationId/$amount';
    // The line must never show an estimate for an ask that is no longer on
    // the sheet, so a changed amount or destination drops the old number at
    // once, before its replacement has arrived.
    if (stamp != _quoteStamp) {
      setState(() {
        _quote = null;
        _quoteFailed = false;
      });
    }
    _quoteStamp = stamp;
    _quoteTimer = Timer(const Duration(milliseconds: 400), () async {
      try {
        final quote = await ref.read(payoutsRepositoryProvider).quote(
              destinationId: destinationId,
              coinAmount: amount,
            );
        if (!mounted || _quoteStamp != stamp) return;
        setState(() {
          _quote = quote;
          _quoteFailed = false;
        });
      } catch (_) {
        if (!mounted || _quoteStamp != stamp) return;
        setState(() => _quoteFailed = true);
      }
    });
  }

  /// The estimate line under the amount, or null while there is nothing
  /// truthful to say.
  String? _quoteLine() {
    final quote = _quote;
    if (quote != null) {
      final minor = int.tryParse(quote.fiatAmountMinor);
      if (minor == null) return null;
      final locale = Localizations.localeOf(context).toString();
      final fiat = NumberFormat.simpleCurrency(
        locale: locale,
        name: quote.currency,
        decimalDigits: 2,
      ).format(minor / 100);
      final afterFees = AppLocalizations.of(context).ui(
        'ui_payouts_quote_after_fees',
        'paid out, after payout fees',
      );
      return '≈ $fiat $afterFees';
    }
    if (_quoteFailed) {
      return AppLocalizations.of(context)
          .ui('ui_payouts_quote_unavailable', 'Estimate unavailable right now');
    }
    return null;
  }

  Future<void> _submit() async {
    final strings = AppLocalizations.of(context);
    final destinationId = _destinationId ?? widget.destinations.first.id;
    final amount = int.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      HapticFeedback.warningNotification();
      _say(
        context,
        strings.ui(
          'ui_payouts_invalid_amount',
          'Enter how many coins to withdraw.',
        ),
      );
      return;
    }
    setState(() {
      _busy = true;
    });
    try {
      final made = await ref.read(payoutsRepositoryProvider).request(
            destinationId: destinationId,
            coinAmount: amount,
            idempotencyKey: PayoutsRepository.newIdempotencyKey(),
          );
      // The automatic pipeline may finish between the answer and this
      // read; the row from the list is the one worth showing.
      var shown = made;
      try {
        for (final row
            in await ref.read(payoutsRepositoryProvider).withdrawals()) {
          if (row.id == made.id) {
            shown = row;
            break;
          }
        }
      } catch (_) {
        // The request itself stands; the list will tell its story.
      }
      if (!mounted) return;
      final navigator = Navigator.of(context);
      navigator.pop();
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => WalletWithdrawalDetailScreen(withdrawal: shown),
        ),
      );
      // The money moment: the request was accepted, and the screen it
      // opened says so twice, once to the eye and once to the hand.
      HapticFeedback.successNotification();
      await widget.onRequested();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
      });
      HapticFeedback.errorNotification();
      _say(context, describeApiError(error, sessionIsLive: true));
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
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(SpacingTokens.space20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SheetTitle(
                  strings.ui(
                    'ui_payouts_request_title',
                    'Request a withdrawal',
                  ),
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
                  Text(
                    strings.ui('ui_payouts_pay_to', 'Pay out to'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  for (final destination in widget.destinations)
                    RadioListTile<String>(
                      value: destination.id,
                      groupValue:
                          _destinationId ?? widget.destinations.first.id,
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        setState(() => _destinationId = value);
                        _scheduleQuote();
                      },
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
                  if (_quoteLine() != null) ...[
                    const SizedBox(height: SpacingTokens.space8),
                    Text(
                      _quoteLine()!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: SpacingTokens.space12),
                  Text(
                    strings.ui(
                      'ui_payouts_request_notice',
                      'Coins are reserved immediately and the transfer is paid '
                          'out automatically.',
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
        ),
      ),
    );
  }
}
