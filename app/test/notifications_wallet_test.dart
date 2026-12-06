import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/notification_model.dart';
import 'package:kyron_app/widgets/notification_item.dart';

/// The wallet rows: a coin purchase and a refund recovery. They are Kyron's,
/// not a person's, and they name what moved and the Google Play order.
NotificationModel _parse(Map<String, dynamic> json) =>
    NotificationModel.fromJson({
      'id': 'x',
      'createdAt': DateTime.now().toIso8601String(),
      'unread': true,
      ...json,
    });

final _purchase = _parse({
  'id': 'purchase:p1',
  'kind': 'purchase',
  'actor': null,
  'wallet': {
    'coins': 500,
    'productId': 'coins_500',
    'orderId': 'GPA.3333-2069-3850-37060',
  },
});

final _refund = _parse({
  'id': 'refund:r1',
  'kind': 'refund',
  'actor': null,
  'wallet': {
    'coins': 100,
    'productId': 'coins_100',
    'orderId': 'GPA.3316-8197-7050-71851',
  },
});

Future<void> _row(WidgetTester tester, NotificationModel row) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotificationItem(notification: row, onTap: () {}),
        ),
      ),
    );

void main() {
  group('a wallet row', () {
    test('reads what the server sent, with nobody named', () {
      expect(_purchase.type, NotificationType.purchase);
      expect(_purchase.actor, isNull);
      expect(_purchase.fromKyron, isTrue);
      expect(_purchase.wallet!.coins, 500);
      expect(_purchase.wallet!.orderId, 'GPA.3333-2069-3850-37060');
      expect(_refund.type, NotificationType.refund);
      expect(_refund.fromKyron, isTrue);
      expect(_refund.wallet!.coins, 100);
    });

    test('survives a row from a server older than the field', () {
      final bare = _parse({'id': 'purchase:p2', 'kind': 'purchase'});
      expect(bare.wallet, isNull);
      expect(bare.fromKyron, isTrue);
    });

    testWidgets('says what the purchase added, and the order', (tester) async {
      await _row(tester, _purchase);
      expect(find.text('500 Kyron Coins were added to your wallet'),
          findsOneWidget);
      expect(find.text('GPA.3333-2069-3850-37060'), findsOneWidget);
    });

    testWidgets('says what the refund removed, and the order', (tester) async {
      await _row(tester, _refund);
      expect(find.text('100 coins were removed — Google Play refund'),
          findsOneWidget);
      expect(find.text('GPA.3316-8197-7050-71851'), findsOneWidget);
    });
  });
}
