import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/services/message_crypto.dart';
import 'package:kyron_app/models/conversation.dart';
import 'package:kyron_app/providers/messages_provider.dart';
import 'package:kyron_app/repositories/messages_repository.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/repositories/keys_repository.dart';
import 'package:kyron_app/services/message_vault.dart';

class _Down implements Exception {}

class _FakeMessages extends MessagesRepository {
  _FakeMessages({
    this.thread = const [],
    this.people = const [],
    this.rows = const [],
    this.sendFails = false,
    this.listFails = false,
  }) : super(ApiClient());

  final List<DirectMessage> thread;
  final List<MessagePerson> people;
  final List<Conversation> rows;
  final bool sendFails;
  final bool listFails;

  final List<String> sent = [];
  final List<String> readMarks = [];
  final List<String> hidden = [];
  final List<String> removed = [];
  int _next = 0;

  @override
  Future<MessagePage> messages(
    String id, {
    String? cursor,
    int limit = 40,
  }) async {
    if (listFails) throw _Down();
    return MessagePage(items: thread, people: people);
  }

  /// What each send said it was answering, in order. Null for a plain one.
  final List<String?> repliedTo = [];

  @override
  Future<DirectMessage> send(
    String id,
    String body, {
    List<PendingMedia> media = const [],
    String? replyToId,
    String? clientRequestId,
    String? linkCard,
    OnceUpload? once,
  }) async {
    sent.add(body);
    repliedTo.add(replyToId);
    if (sendFails) throw _Down();
    return DirectMessage(
      id: 'server-${_next++}',
      body: body,
      senderId: 'me',
      createdAt: DateTime(2026, 1, 2),
      replyToId: replyToId,
    );
  }

  @override
  Future<void> markRead(String id) async => readMarks.add(id);

  @override
  Future<void> hide(String id) async => hidden.add(id);

  @override
  Future<void> remove(String id) async => removed.add(id);

  @override
  Future<ConversationPage> conversations({
    String? cursor,
    int limit = 30,
    ConversationFilter filter = ConversationFilter.all,
  }) async {
    if (listFails) throw _Down();
    return ConversationPage(items: rows);
  }
}

DirectMessage _msg(String id, String body, String sender, DateTime at) =>
    DirectMessage(id: id, body: body, senderId: sender, createdAt: at);

/// A vault that has never been unlocked.
///
/// With no keypair it seals nothing and opens nothing, so every message goes
/// and arrives exactly as it was written -- which is what these tests are
/// about, and what a conversation with somebody whose app has no key does.
MessageVault _lockedVault() => MessageVault(KeysRepository(ApiClient()));

void main() {
  group('a thread', () {
    test(
      'is held oldest last, whichever order the server answers in',
      () async {
        // The server pages newest first, because that is what a cursor over
        // "most recent" has to do. A chat is read the other way round.
        final repo = _FakeMessages(
          thread: [
            _msg('c', 'third', 'me', DateTime(2026, 1, 3)),
            _msg('b', 'second', 'them', DateTime(2026, 1, 2)),
            _msg('a', 'first', 'me', DateTime(2026, 1, 1)),
          ],
        );
        final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
        await pumpEventQueue();

        expect(notifier.state.messages.map((m) => m.body), [
          'first',
          'second',
          'third',
        ]);
      },
    );

    test('marks itself read when it opens', () async {
      final repo = _FakeMessages();
      ThreadNotifier(repo, _lockedVault(), 'c1');
      await pumpEventQueue();
      expect(repo.readMarks, ['c1']);
    });

    test('carries who is in it, for the header', () async {
      const ada = MessagePerson(id: 'ada', name: 'Ada', username: 'ada');
      final notifier = ThreadNotifier(
        _FakeMessages(people: const [ada]),
        _lockedVault(),
        'c1',
      );
      await pumpEventQueue();
      expect(notifier.state.people.single.id, 'ada');
    });

    test('shows what was typed before the server has it', () async {
      // A chat that sits still until a round trip completes feels broken on a
      // slow connection.
      final repo = _FakeMessages();
      final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
      await pumpEventQueue();

      final sending = notifier.send('hello', senderId: 'me');
      expect(notifier.state.messages.single.body, 'hello');
      expect(notifier.state.messages.single.sending, isTrue);

      await sending;
      expect(notifier.state.messages.single.sending, isFalse);
      expect(notifier.state.messages.single.id, 'server-0');
    });

    test('keeps a message that failed, and says so', () async {
      // Quietly dropping it loses what somebody wrote.
      final repo = _FakeMessages(sendFails: true);
      final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
      await pumpEventQueue();

      await notifier.send('hello', senderId: 'me');

      expect(notifier.state.messages.single.body, 'hello');
      expect(notifier.state.messages.single.failed, isTrue);
      expect(notifier.state.messages.single.sending, isFalse);
    });

    test('sends a failed one again without duplicating it', () async {
      final repo = _FakeMessages(sendFails: true);
      final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
      await pumpEventQueue();
      await notifier.send('hello', senderId: 'me');

      await notifier.retry(notifier.state.messages.single);

      expect(notifier.state.messages, hasLength(1));
      expect(repo.sent, ['hello', 'hello']);
    });

    test('will not send nothing', () async {
      final repo = _FakeMessages();
      final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
      await pumpEventQueue();

      await notifier.send('   ', senderId: 'me');

      expect(repo.sent, isEmpty);
      expect(notifier.state.messages, isEmpty);
    });

    test('drops a failed message without asking the server', () async {
      final repo = _FakeMessages(sendFails: true);
      final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
      await pumpEventQueue();
      await notifier.send('hello', senderId: 'me');

      await notifier.remove(notifier.state.messages.single);

      expect(notifier.state.messages, isEmpty);
      expect(repo.removed, isEmpty);
    });

    test(
      'fills in the ticks when the other side reads, without refetching',
      () async {
        final repo = _FakeMessages(
          thread: [
            _msg('a', 'mine', 'me', DateTime(2026, 1, 1)),
            _msg('b', 'theirs', 'them', DateTime(2026, 1, 2)),
          ],
        );
        final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
        await pumpEventQueue();
        final before = repo.readMarks.length;

        notifier.markSeenByOther('me');

        // Only the reader's own bubbles: "seen" is about whether the other
        // person has looked, and their own messages were never unseen.
        final byId = {for (final m in notifier.state.messages) m.id: m};
        expect(byId['a']!.seen, isTrue);
        expect(byId['b']!.seen, isFalse);
        // And no round trip: refetching would blink a thread being read.
        expect(repo.readMarks.length, before);
      },
    );

    test('does nothing when there is nothing left to mark', () async {
      final repo = _FakeMessages(
        thread: [_msg('a', 'theirs', 'them', DateTime(2026, 1, 1))],
      );
      final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
      await pumpEventQueue();
      final before = notifier.state.messages;

      notifier.markSeenByOther('me');

      expect(identical(notifier.state.messages, before), isTrue);
    });

    test('takes a withdrawn message off the screen', () async {
      final repo = _FakeMessages(
        thread: [
          _msg('a', 'one', 'them', DateTime(2026, 1, 1)),
          _msg('b', 'two', 'them', DateTime(2026, 1, 2)),
        ],
      );
      final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
      await pumpEventQueue();

      notifier.withdrawn('a');

      // A message that stays put until the thread is reopened was not really
      // deleted.
      expect(notifier.state.messages.map((m) => m.id), ['b']);
      expect(repo.removed, isEmpty);
    });

    test('ignores a withdrawal for something it never held', () async {
      final repo = _FakeMessages(
        thread: [_msg('a', 'one', 'them', DateTime(2026, 1, 1))],
      );
      final notifier = ThreadNotifier(repo, _lockedVault(), 'c1');
      await pumpEventQueue();

      notifier.withdrawn('somewhere-else');

      expect(notifier.state.messages, hasLength(1));
    });

    test('says why it could not be read', () async {
      final notifier = ThreadNotifier(
        _FakeMessages(listFails: true),
        _lockedVault(),
        'c1',
      );
      await pumpEventQueue();
      expect(notifier.state.error, isNotNull);
      expect(notifier.state.loadingFirstPage, isFalse);
    });
  });

  group('the conversation list', () {
    Conversation row(String id, {int unread = 0}) => Conversation(
          id: id,
          people: [MessagePerson(id: 'p-$id', name: 'Person $id')],
          unread: unread,
          lastMessageAt: DateTime(2026, 1, 1),
        );

    test('clears a badge once the thread has been opened', () async {
      final repo = _FakeMessages(rows: [row('a', unread: 3)]);
      final notifier = ConversationListNotifier(repo);
      await pumpEventQueue();

      notifier.markRead('a');

      expect(notifier.state.items.single.unread, 0);
    });

    test('takes a removed conversation off the list at once', () async {
      final repo = _FakeMessages(rows: [row('a'), row('b')]);
      final notifier = ConversationListNotifier(repo);
      await pumpEventQueue();

      await notifier.hide(notifier.state.items.first);

      expect(notifier.state.items.map((c) => c.id), ['b']);
      expect(repo.hidden, ['a']);
    });

    test('shows the last message opened, never its ciphertext', () async {
      // The list printed the body as the server held it: `k2.` and a few
      // hundred characters of base64, under the person's name.
      final crypto = MessageCrypto();
      final ada = await crypto.newKeyPair();
      final bo = await crypto.newKeyPair();
      final eve = await crypto.newKeyPair();
      Future<String> sealFor(String text, SimpleKeyPair reader) async =>
          (await crypto.sealForDevices(
            text,
            mine: ada,
            devices: [
              await ada.extractPublicKey(),
              await reader.extractPublicKey(),
            ],
          ))
              .encode();

      Conversation rowWith(String id, String body) => Conversation(
            id: id,
            people: const [MessagePerson(id: 'ada', name: 'Ada')],
            lastMessage: _msg('m-$id', body, 'ada', DateTime(2026, 3, 4)),
            lastMessageAt: DateTime(2026, 3, 4),
          );

      final repo = _FakeMessages(
        rows: [
          rowWith('sealed', await sealFor('see you at six', bo)),
          rowWith('not-for-me', await sealFor('a secret', eve)),
          rowWith('plain', 'written before keys'),
        ],
      );
      final notifier = ConversationListNotifier(
        repo,
        vault: MessageVault(KeysRepository(ApiClient()))..adopt(bo),
      );
      await notifier.refresh();

      final last = {
        for (final row in notifier.state.items) row.id: row.lastMessage!,
      };
      expect(last['sealed']!.body, 'see you at six');
      expect(last['sealed']!.unreadable, isFalse);
      // One this phone cannot open is marked, and carries no ciphertext for
      // anything to print by mistake.
      expect(last['not-for-me']!.unreadable, isTrue);
      expect(last['not-for-me']!.body, isEmpty);
      expect(last['plain']!.body, 'written before keys');
    });

    test(
      'asks the server for the unread tab rather than filtering a page',
      () async {
        // Filtering after paging gives short pages and a tab that looks empty
        // while there is more behind the cursor.
        var askedUnread = false;
        final repo = _UnreadSpy(() => askedUnread = true);
        ConversationListNotifier(repo, filter: ConversationFilter.unread);
        await pumpEventQueue();
        expect(askedUnread, isTrue);
      },
    );
  });
}

class _UnreadSpy extends MessagesRepository {
  _UnreadSpy(this.onUnread) : super(ApiClient());
  final void Function() onUnread;

  @override
  Future<ConversationPage> conversations({
    String? cursor,
    int limit = 30,
    ConversationFilter filter = ConversationFilter.all,
  }) async {
    if (filter == ConversationFilter.unread) onUnread();
    return const ConversationPage();
  }
}
