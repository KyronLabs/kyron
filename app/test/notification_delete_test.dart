import 'package:flutter/material.dart';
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

/// A horizontal drag, in small steps: one big jump of the finger is eaten by
/// the gesture arena's slop, and the row never hears a single update.
Future<void> _slide(WidgetTester tester, Finder finder, double dx) async {
  final gesture = await tester.startGesture(tester.getCenter(finder));
  for (var i = 0; i < 8; i++) {
    await gesture.moveBy(Offset(dx / 8, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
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

  group('one row aside at a time', () {
    NotificationModel row(String id) => NotificationModel.fromJson({
          'id': id,
          'kind': 'like',
          'createdAt': DateTime.now()
              .subtract(const Duration(hours: 1))
              .toIso8601String(),
          'actor': {'id': 'u2', 'name': 'Weaver', 'username': 'weaver'},
          'content': 'Cool $id!',
        });

    Future<void> pumpTwo(
      WidgetTester tester,
      ValueNotifier<String?> reveal,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                NotificationItem(
                  notification: row('n1'),
                  onTap: () {},
                  onDelete: () {},
                  reveal: reveal,
                ),
                NotificationItem(
                  notification: row('n2'),
                  onTap: () {},
                  onDelete: () {},
                  reveal: reveal,
                ),
              ],
            ),
          ),
        ),
      );
    }

    testWidgets('a long press on the second slides the first back',
        (tester) async {
      final reveal = ValueNotifier<String?>(null);
      await pumpTwo(tester, reveal);

      await _hold(tester, find.text('Cool n1!'));
      expect(
        find.byKey(const ValueKey('notification-delete-n1')).hitTestable(),
        findsOneWidget,
      );

      await _hold(tester, find.text('Cool n2!'));

      // Both at once: the second is aside, the first is back where it was.
      expect(
        find.byKey(const ValueKey('notification-delete-n2')).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('notification-delete-n1')).hitTestable(),
        findsNothing,
      );
    });

    testWidgets('a swipe left opens it without a long press', (tester) async {
      final reveal = ValueNotifier<String?>(null);
      await pumpTwo(tester, reveal);

      await _slide(tester, find.text('Cool n1!'), -80);

      expect(
        find.byKey(const ValueKey('notification-delete-n1')).hitTestable(),
        findsOneWidget,
      );
      expect(reveal.value, 'n1');
    });

    testWidgets('a drag back slides it shut, and the row opens again',
        (tester) async {
      final opened = <String>[];
      final reveal = ValueNotifier<String?>(null);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationItem(
              notification: _row(),
              onTap: () => opened.add('row'),
              onDelete: () {},
              reveal: reveal,
            ),
          ),
        ),
      );

      await _hold(tester, find.text('Cool!'));
      expect(find.byKey(_deleteKey).hitTestable(), findsOneWidget);

      await _slide(tester, find.text('Cool!'), 80);

      expect(find.byKey(_deleteKey).hitTestable(), findsNothing);
      expect(reveal.value, isNull);

      await tester.tap(find.text('Cool!'));
      await tester.pumpAndSettle();
      expect(opened, ['row']);
    });
  });

  group('the screen', () {
    testWidgets('a scroll puts a slid-aside row back', (tester) async {
      final rows = [
        for (var i = 1; i <= 8; i++)
          NotificationModel.fromJson({
            'id': 'like:l$i',
            'kind': 'like',
            'createdAt':
                DateTime.now().subtract(Duration(hours: i)).toIso8601String(),
            'actor': {
              'id': 'u$i',
              'name': 'Weaver $i',
              'username': 'weaver$i',
            },
            'content': 'Cool $i!',
          }),
      ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationsRepositoryProvider.overrideWithValue(_Repo(rows)),
          ],
          child: const MaterialApp(home: NotificationsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await _hold(tester, find.text('Cool 1!'));
      expect(
        find.byKey(const ValueKey('notification-delete-like:l1')).hitTestable(),
        findsOneWidget,
      );

      await tester.drag(find.text('Cool 4!'), const Offset(0, -120));
      await tester.pumpAndSettle();
      await tester.drag(find.text('Cool 4!'), const Offset(0, 120));
      await tester.pumpAndSettle();

      // The row is back in view, but the scroll slid it home.
      expect(
        find.byKey(const ValueKey('notification-delete-like:l1')).hitTestable(),
        findsNothing,
      );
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
