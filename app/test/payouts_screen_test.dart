import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/gift.dart';
import 'package:kyron_app/models/payout.dart';
import 'package:kyron_app/providers/gifts_provider.dart';
import 'package:kyron_app/providers/payouts_provider.dart';
import 'package:kyron_app/repositories/gifts_repository.dart';
import 'package:kyron_app/repositories/payouts_repository.dart';
import 'package:kyron_app/screens/payouts_screen.dart';
import 'package:kyron_app/widgets/action_button.dart';

/// The creator payout surface: what is available, the withdrawal history,
/// and the request flow -- which needs a destination to be selectable and
/// refuses an unreadable amount.
class _Payouts extends Fake implements PayoutsRepository {
  _Payouts({this.destinations, this.withdrawals, this.onRequest});

  final List<PayoutDestination>? destinations;
  final List<CreatorWithdrawal>? withdrawals;
  final CreatorWithdrawal? Function(String destinationId, int coinAmount)?
      onRequest;

  final List<({String destinationId, int coinAmount})> requested = [];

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
      destinations ?? const [];

  @override
  Future<List<CreatorWithdrawal>> withdrawals() async =>
      withdrawals ?? const [];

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
  _Gifts(this.wallet);
  final GiftWallet wallet;

  @override
  Future<GiftWallet> wallet() async => wallet;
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

Future<void> _pump(
  WidgetTester tester, {
  required PayoutsRepository payouts,
  GiftWallet wallet,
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
  testWidgets('shows the available balance and the withdrawal history',
      (tester) async {
    await _pump(
      tester,
      wallet: _wallet(available: 100),
      payouts: _Payouts(
        destinations: [_destination()],
        withdrawals: [
          _withdrawal(status: 'PAID'),
          _withdrawal(status: 'FAILED', failureCode: 'PROVIDER_REJECTED'),
        ],
      ),
    );

    expect(find.text('100 coins'), findsNWidgets(3));
    expect(find.text('Withdrawal requests'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
    expect(find.textContaining('PROVIDER_REJECTED'), findsOneWidget);
    expect(find.textContaining('8.50'), findsNWidgets(2));
  });

  testWidgets('explains itself when no destination exists', (tester) async {
    await _pump(
      tester,
      wallet: _wallet(available: 0),
      payouts: _Payouts(withdrawals: []),
    );

    expect(
      find.textContaining('set up with our team'),
      findsOneWidget,
    );
    final button = tester.widget<ActionButton>(
      find.widgetWithText(ActionButton, 'Request a withdrawal'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a request names the destination and the coin amount',
      (tester) async {
    final payouts = _Payouts(
      destinations: [_destination()],
      withdrawals: [],
      onRequest: (destinationId, coinAmount) =>
          destinationId == 'dest-1' && coinAmount == 100
              ? _withdrawal()
              : null,
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      '100',
    );
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();

    expect(payouts.requested, hasLength(1));
    expect(payouts.requested.single.destinationId, 'dest-1');
    expect(payouts.requested.single.coinAmount, 100);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('a refused request says what the server said', (tester) async {
    final payouts = _Payouts(
      destinations: [_destination()],
      withdrawals: [],
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      '100',
    );
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();

    expect(payouts.requested, hasLength(1));
    expect(
      find.textContaining('available withdrawable earnings'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('an unreadable amount is refused before any request',
      (tester) async {
    final payouts = _Payouts(
      destinations: [_destination()],
      withdrawals: [],
    );
    await _pump(tester, wallet: _wallet(available: 200), payouts: payouts);

    await tester.tap(find.text('Request a withdrawal'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'abc',
    );
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();

    expect(payouts.requested, isEmpty);
    expect(
      find.textContaining('how many coins'),
      findsOneWidget,
    );
  });
}
