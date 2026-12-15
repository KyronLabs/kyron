import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/gift.dart';
import 'package:kyron_app/models/payout.dart';
import 'package:kyron_app/providers/gifts_provider.dart';
import 'package:kyron_app/providers/payouts_provider.dart';
import 'package:kyron_app/repositories/gifts_repository.dart';
import 'package:kyron_app/repositories/payouts_repository.dart';
import 'package:kyron_app/screens/browser/browser_engine.dart';
import 'package:kyron_app/screens/browser/browser_route.dart';
import 'package:kyron_app/screens/payouts_screen.dart';
import 'package:kyron_app/screens/wallet_withdrawal_detail_screen.dart';
import 'package:kyron_app/widgets/action_button.dart';

/// The creator payout surface: what is available, the automatic payout
/// explainer, and the request flow -- which needs a destination to be
/// selectable and refuses an unreadable amount.
class _Payouts extends Fake implements PayoutsRepository {
  _Payouts({
    this.destinationList,
    this.withdrawalList,
    this.onRequest,
    this.quoteFor,
    this.countries = const ['GH'],
    this.onSetup,
  });

  final List<PayoutDestination>? destinationList;
  final List<CreatorWithdrawal>? withdrawalList;
  final CreatorWithdrawal? Function(String, int)? onRequest;
  final WithdrawalQuote? Function(String, int)? quoteFor;
  final List<String> countries;
  final PayoutMethodSetup? Function(String)? onSetup;

  final List<({String destinationId, int coinAmount})> requested = [];
  final List<String> setupCountries = [];

  Object _refusal() => DioException(
        requestOptions: RequestOptions(path: '/payouts/withdrawals'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/payouts/withdrawals'),
          statusCode: 400,
          data: {
            'message':
                'The creator does not have enough available withdrawable '
                    'earnings.',
          },
        ),
      );

  @override
  Future<List<PayoutDestination>> destinations() async =>
      destinationList ?? const [];

  @override
  Future<WithdrawalQuote> quote({
    required String destinationId,
    required int coinAmount,
  }) async {
    final priced = quoteFor?.call(destinationId, coinAmount);
    if (priced == null) {
      throw _refusal();
    }
    return priced;
  }

  @override
  Future<List<CreatorWithdrawal>> withdrawals() async =>
      withdrawalList ?? const [];

  @override
  Future<List<String>> supportedPayoutCountries() async => countries;

  @override
  Future<PayoutMethodSetup> startPayoutMethodSetup({
    required String countryCode,
  }) async {
    setupCountries.add(countryCode);
    final made = onSetup?.call(countryCode);
    if (made == null) {
      throw _refusal();
    }
    return made;
  }

  @override
  Future<CreatorWithdrawal> request({
    required String destinationId,
    required int coinAmount,
    required String idempotencyKey,
  }) async {
    requested.add((destinationId: destinationId, coinAmount: coinAmount));
    final made = onRequest?.call(destinationId, coinAmount);
    if (made == null) {
      throw _refusal();
    }
    return made;
  }
}

class _Gifts extends Fake implements GiftsRepository {
  _Gifts(this.current);
  final GiftWallet current;

  @override
  Future<GiftWallet> wallet() async => current;
}

PayoutDestination _destination() => PayoutDestination(
      id: 'dest-1',
      providerCode: 'sandbox',
      countryCode: 'US',
      currency: 'USD',
      status: 'ACTIVE',
      createdAt: DateTime(2026, 12, 6, 21, 40),
    );

CreatorWithdrawal _withdrawal({
  String status = 'REQUESTED',
  String? failureCode,
}) =>
    CreatorWithdrawal(
      id: 'wd-1',
      status: status,
      coinAmount: 100,
      currency: 'USD',
      fiatAmountMinor: '850',
      requestedAt: DateTime(2026, 12, 6, 22, 23),
      failureCode: failureCode,
      destination: _destination(),
      attempts: const [],
    );

GiftWallet _wallet({int? available}) => GiftWallet(
      coins: 0,
      earned: 200,
      withdrawableEarned: 200,
      availableEarned: available,
    );

/// A browser engine that draws nothing, so tapping "Add payout method" can
/// open the hosted page without a real web view, which asserts on
/// construction in a test.
class _NoEngine implements BrowserEngine {
  @override
  Widget view() => const SizedBox.expand();

  @override
  Future<void> load(Uri url) async {}

  @override
  Future<void> reload() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> goBack() async {}

  @override
  Future<void> goForward() async {}

  @override
  void dispose() {}
}

void _useNoBrowserEngine() {
  BrowserRoute.engineFactory = (tab, host) => _NoEngine();
  addTearDown(() {
    BrowserRoute.engineFactory = WebViewEngine.new;
  });
}

PayoutMethodSetup _setup() => PayoutMethodSetup(
      url: 'https://connect.bachs.io/setup/example',
      expiresAt: DateTime(2026, 12, 20, 12, 0),
      accountStatus: 'PENDING',
    );

Future<void> _pump(
  WidgetTester tester, {
  required PayoutsRepository payouts,
  required GiftWallet wallet,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(420, 960);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        payoutsRepositoryProvider.overrideWithValue(payouts),
        giftsRepositoryProvider.overrideWithValue(_Gifts(wallet)),
      ],
      child: const MaterialApp(home: PayoutsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the balance and points to the wallet transactions', (
    tester,
  ) async {
    await _pump(
      tester,
      wallet: _wallet(available: 100),
      payouts: _Payouts(
        destinationList: [_destination()],
        withdrawalList: [
          _withdrawal(status: 'PAID'),
          _withdrawal(status: 'FAILED', failureCode: 'PROVIDER_REJECTED'),
        ],
      ),
    );

    expect(find.text('100 coins'), findsOneWidget);
    expect(find.textContaining('run themselves'), findsOneWidget);
    expect(find.textContaining('Transactions list'), findsOneWidget);
    expect(find.text('Withdrawal requests'), findsNothing);
    expect(find.text('Paid'), findsNothing);
    expect(find.textContaining('PROVIDER_REJECTED'), findsNothing);
  });

  testWidgets('explains itself when no destination exists', (tester) async {
    await _pump(
      tester,
      wallet: _wallet(available: 0),
      payouts: _Payouts(withdrawalList: []),
    );

    expect(find.textContaining('set up with our team'), findsOneWidget);
    final button = tester.widget<ActionButton>(
      find.widgetWithText(ActionButton, 'Request a withdrawal'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('adds a payout method in the one supported country', (
    tester,
  ) async {
    _useNoBrowserEngine();
    final payouts = _Payouts(onSetup: (_) => _setup());
    await _pump(
      tester,
      wallet: _wallet(available: 0),
      payouts: payouts,
    );

    await tester.tap(find.text('Add payout method'));
    await tester.pumpAndSettle();

    expect(payouts.setupCountries, ['GH']);
    expect(find.text('Choose your payout country'), findsNothing);
  });

  testWidgets('asks which country when several are supported', (tester) async {
    _useNoBrowserEngine();
    final payouts = _Payouts(
      countries: ['GH', 'NG', 'US'],
      onSetup: (_) => _setup(),
    );
    await _pump(
      tester,
      wallet: _wallet(available: 0),
      payouts: payouts,
    );

    await tester.tap(find.text('Add payout method'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your payout country'), findsOneWidget);

    await tester.tap(find.text('NG'));
    await tester.pumpAndSettle();

    expect(payouts.setupCountries, ['NG']);
  });

  testWidgets('reaches every country in a long list', (tester) async {
    _useNoBrowserEngine();
    final payouts = _Payouts(
      countries: [
        'GH',
        'NG',
        'KE',
        'ZA',
        'US',
        'GB',
        'FR',
        'DE',
        'ES',
        'IT',
        'PT',
        'BR',
      ],
      onSetup: (_) => _setup(),
    );
    await _pump(
      tester,
      wallet: _wallet(available: 0),
      payouts: payouts,
    );

    await tester.tap(find.text('Add payout method'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('BR'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('BR'));
    await tester.pumpAndSettle();

    expect(payouts.setupCountries, ['BR']);
  });

  testWidgets('re-recorded destinations collapse into one choice', (
    tester,
  ) async {
    final payouts = _Payouts(
      destinationList: [
        _destination(),
        PayoutDestination(
          id: 'dest-2',
          providerCode: 'sandbox',
          countryCode: 'US',
          currency: 'USD',
          status: 'ACTIVE',
          createdAt: DateTime(2026, 12, 6, 22, 0),
        ),
      ],
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();

    expect(find.text('Pay out to'), findsOneWidget);
    expect(find.byType(RadioListTile<String>), findsOneWidget);
  });

  testWidgets('a request names the destination and the coin amount', (
    tester,
  ) async {
    final payouts = _Payouts(
      destinationList: [_destination()],
      withdrawalList: [],
      onRequest: (destinationId, coinAmount) {
        if (destinationId == 'dest-1' && coinAmount == 100) {
          return _withdrawal();
        }
        return null;
      },
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '100');
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();

    expect(payouts.requested, hasLength(1));
    expect(payouts.requested.single.destinationId, 'dest-1');
    expect(payouts.requested.single.coinAmount, 100);
    expect(find.byType(TextField), findsNothing);
    // The request lands on its own detail screen, not back on the list.
    expect(find.byType(WalletWithdrawalDetailScreen), findsOneWidget);
  });

  testWidgets('a refused request says what the server said', (tester) async {
    final payouts = _Payouts(
      destinationList: [_destination()],
      withdrawalList: [],
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '100');
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();

    expect(payouts.requested, hasLength(1));
    expect(
      find.textContaining('available withdrawable earnings'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('an unreadable amount is refused before any request', (
    tester,
  ) async {
    final payouts = _Payouts(
      destinationList: [_destination()],
      withdrawalList: [],
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();

    expect(payouts.requested, isEmpty);
    expect(find.textContaining('how many coins'), findsOneWidget);
  });

  testWidgets('the payout amount is disclosed before the request is made', (
    tester,
  ) async {
    final payouts = _Payouts(
      destinationList: [_destination()],
      withdrawalList: [],
      quoteFor: (destinationId, coinAmount) =>
          destinationId == 'dest-1' && coinAmount == 100
              ? const WithdrawalQuote(currency: 'USD', fiatAmountMinor: '850')
              : null,
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();
    expect(find.textContaining('after payout fees'), findsNothing);

    await tester.enterText(find.byType(TextField), '100');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.textContaining('after payout fees'), findsOneWidget);
    expect(find.textContaining(r'$8.50'), findsOneWidget);
  });

  testWidgets('a broken quote says so rather than showing a number', (
    tester,
  ) async {
    final payouts = _Payouts(
      destinationList: [_destination()],
      withdrawalList: [],
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '100');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.textContaining('Estimate unavailable'), findsOneWidget);
    expect(find.textContaining('after payout fees'), findsNothing);
  });

  testWidgets('a changed amount drops the estimate it no longer matches', (
    tester,
  ) async {
    final payouts = _Payouts(
      destinationList: [_destination()],
      withdrawalList: [],
      quoteFor: (destinationId, coinAmount) {
        if (coinAmount == 100) {
          return const WithdrawalQuote(
            currency: 'USD',
            fiatAmountMinor: '850',
          );
        }
        return null;
      },
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '100');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.textContaining(r'$8.50'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '200');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.textContaining(r'$8.50'), findsNothing);
    expect(find.textContaining('Estimate unavailable'), findsOneWidget);
  });

  testWidgets('a reversed withdrawal says reversed, not requested', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 960);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: WalletWithdrawalDetailScreen(
          withdrawal: _withdrawal(status: 'REVERSED'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reversed'), findsOneWidget);
  });
}
