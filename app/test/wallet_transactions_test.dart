import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/gift.dart';
import 'package:kyron_app/models/user.dart';
import 'package:kyron_app/providers/auth_provider.dart';
import 'package:kyron_app/providers/gifts_provider.dart';
import 'package:kyron_app/repositories/gifts_repository.dart';
import 'package:kyron_app/screens/wallet_transaction_detail_screen.dart';
import 'package:kyron_app/screens/wallet_transactions_screen.dart';

/// The transaction history: purchases name their Play order, refund
/// adjustments are rows of their own, and a purchase opens a detail screen
/// that says what happened and whether the order can still be refunded.
class _Gifts extends Fake implements GiftsRepository {
  _Gifts(this.rows);
  final List<WalletTransaction> rows;

  @override
  Future<List<WalletTransaction>> transactions() async => rows;
}

void _pump(WidgetTester tester, List<WalletTransaction> rows) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(420, 960);
  addTearDown(tester.view.reset);
  tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentAuthUserProvider.overrideWith(
          (ref) => User(id: 'me', email: 'me@example.test'),
        ),
        giftsRepositoryProvider.overrideWithValue(_Gifts(rows)),
      ],
      child: const MaterialApp(home: WalletTransactionsScreen(userId: 'me')),
    ),
  );
}

WalletTransaction _purchase({bool refundable = true, String? status}) =>
    WalletTransaction(
      id: 'grant:1',
      kind: 'PURCHASE_GRANT',
      amount: 1000,
      time: DateTime(2026, 12, 6, 11, 20),
      orderId: 'GPA.3300-9077-7880-26773',
      productId: 'coins_1000',
      purchaseStatus: status ?? 'CONSUMED',
      refundable: refundable,
    );

void main() {
  testWidgets('a purchase row names its Play order and opens its detail',
      (tester) async {
    _pump(tester, [_purchase()]);
    await tester.pumpAndSettle();

    expect(find.text('Purchased coins'), findsOneWidget);
    expect(find.text('+1,000'), findsOneWidget);
    expect(find.text('GPA.3300-9077-7880-26773'), findsOneWidget);

    await tester.tap(find.text('Purchased coins'));
    await tester.pumpAndSettle();

    expect(find.text('Coins purchased'), findsOneWidget);
    expect(find.text('coins_1000'), findsOneWidget);
    expect(find.text('GPA.3300-9077-7880-26773'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(
      find.textContaining('still refundable because none'),
      findsOneWidget,
    );
    expect(find.text('Request a refund on Google Play'), findsOneWidget);
  });

  testWidgets('a spent purchase explains why it is no longer refundable',
      (tester) async {
    _pump(tester, [_purchase(refundable: false)]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Purchased coins'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('no longer refundable'),
      findsOneWidget,
    );
    expect(find.text('Request a refund on Google Play'), findsNothing);
  });

  testWidgets('a refund adjustment is a row with its own detail',
      (tester) async {
    _pump(tester, [
      const WalletTransaction(
        id: 'recovery:1',
        kind: 'RECOVERY',
        amount: -1000,
        time: DateTime(2026, 12, 6, 13, 17),
        orderId: 'GPA.3300-9077-7880-26773',
        adjustmentId: 'd08ca245-cdcd-493c-8d29-d3da032eef7f',
        verifiedRefundCoins: 1000,
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Refund — coins removed'), findsOneWidget);
    expect(find.text('-1,000'), findsOneWidget);

    await tester.tap(find.text('Refund — coins removed'));
    await tester.pumpAndSettle();

    expect(find.text('Refund — coins removed'), findsOneWidget);
    expect(find.text('1,000'), findsOneWidget);
    expect(find.text('d08ca245-cdcd-493c-8d29-d3da032eef7f'), findsOneWidget);
    expect(find.textContaining('verified refund from Google Play'),
        findsOneWidget);
    expect(find.text('Contact support'), findsOneWidget);
  });
}
