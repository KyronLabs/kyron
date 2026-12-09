import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/notification_model.dart';
import 'package:kyron_app/providers/notifications_provider.dart';
import 'package:kyron_app/repositories/notifications_repository.dart';
import 'package:kyron_app/screens/notifications_screen.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/widgets/notification_item.dart';

NotificationModel _row() => NotificationModel.fromJson({
      'id': 'like:l1',
      'kind': 'like',
      'createdAt':
          DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
      'actor': {'id': 'u2', 'name': 'Weaver', 'username': 'weaver'},
      'postId': 'p1',
      'postSnippet': 'psst.. did you watch yesterday\'s spacewalk?',
      'content': 'Cool!',
    });

const _deleteKey = ValueKey('notification-delete-like:l1');

/// A hold comfortably past the long-press deadline, so a row without a long
/// press of its own does not race the deadline and read the gesture as a tap.
Future<void> _hold(WidgetTester tester, Finder finder) async {
  final gesture = await tester.startGesture(tester.getCenter(finder));
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  group('a row that can be dismissed', () {
    late List<String> done;

    Future<void> pump(WidgetTester tester) async {
      done = [];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationItem(
              notification: _row(),
              onTap: () => done.add('row'),
              onDelete: () => done.add('delete'),
            ),
          ),
        ),
      );
    }

    testWidgets('a long press slides it left and shows Delete', (tester) async {
      await pump(tester);
      // The strip is there all along, under the row: what matters is that it
      // cannot be touched until the row has moved aside.
      expect(find.byKey(_deleteKey).hitTestable(), findsNothing);

      await _hold(tester, find.text('Cool!'));

      expect(find.byKey(_deleteKey).hitTestable(), findsOneWidget);
      expect(done, isEmpty);
    });

    testWidgets('Delete carries the wish out', (tester) async {
      await pump(tester);
      await _hold(tester, find.text('Cool!'));

      await tester.tap(find.byKey(_deleteKey));
      await tester.pumpAndSettle();

      expect(done, ['delete']);
    });

    testWidgets('with the row aside, a tap puts it back instead of opening',
        (tester) async {
      await pump(tester);
      await _hold(tester, find.text('Cool!'));

      await tester.tap(find.text('Cool!'));
      await tester.pumpAndSettle();

      expect(done, isEmpty);
      expect(find.byKey(_deleteKey).hitTestable(), findsNothing);
    });
  });

  testWidgets('a row that cannot be dismissed has nothing to reveal',
      (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotificationItem(
            notification: _row(),
            onTap: () => opened.add('row'),
          ),
        ),
      ),
    );

    await _hold(tester, find.text('Cool!'));

    // No delete strip, and the hold reads as the tap it is.
    expect(find.byKey(_deleteKey), findsNothing);
    expect(opened, ['row']);
  });

  group('the list lets a row go', () {
    testWidgets('at once, and for good when the server agrees', (tester) async {
      late _Repo repo;
      repo = _Repo([_row()]);
      final container = ProviderContainer(
        overrides: [notificationsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      await container.read(notificationListProvider(null).notifier).refresh();

      expect(
        container
            .read(notificationListProvider(null))
            .items
            .map((row) => row.id),
        ['like:l1'],
      );

      final dismissed = await container
          .read(notificationListProvider(null).notifier)
          .dismiss('like:l1');

      expect(dismissed, isTrue);
      expect(repo.deleted, ['like:l1']);
      expect(
        container.read(notificationListProvider(null)).items,
        isEmpty,
      );
    });

    testWidgets('but comes back when the server says no', (tester) async {
      final container = ProviderContainer(
        overrides: [
          notificationsRepositoryProvider
              .overrideWithValue(_Repo([_row()], fails: true)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(notificationListProvider(null).notifier).refresh();

      final dismissed = await container
          .read(notificationListProvider(null).notifier)
          .dismiss('like:l1');

      expect(dismissed, isFalse);
      expect(
        container
            .read(notificationListProvider(null))
            .items
            .map((row) => row.id),
        ['like:l1'],
      );
    });

    test('another tab hides the row without a round trip', () async {
      final repo = _Repo([_row()]);
      final notifier = NotificationListNotifier(repo, kind: null);
      await notifier.refresh();

      notifier.hide('like:l1');

      expect(notifier.state.items, isEmpty);
      expect(repo.deleted, isEmpty);
    });
  });
}

class _Repo extends NotificationsRepository {
  _Repo(this.rows, {this.fails = false}) : super(ApiClient());
  final List<NotificationModel> rows;
  final bool fails;
  final deleted = <String>[];

  @override
  Future<NotificationPage> list({
    String? cursor,
    int limit = 30,
    NotificationType? kind,
  }) async =>
      NotificationPage(items: rows);

  @override
  Future<int> unreadCount() async => 0;

  @override
  Future<void> markSeen() async {}

  @override
  Future<void> delete(String notificationId) async {
    if (fails) throw Exception('the server said no');
    deleted.add(notificationId);
  }
}
