// lib/providers/messages_provider.dart
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/conversation.dart';
import '../models/message_link_card.dart';
import '../models/post_media.dart';
import '../repositories/feed_repository.dart';
import '../repositories/messages_repository.dart';

export '../repositories/messages_repository.dart' show ConversationFilter;
import '../services/app_log.dart';
import '../services/send_outbox.dart';
import '../utils/api_error_message.dart';
import 'api_client_provider.dart';
import 'community_chats_provider.dart' show communityChatsRepositoryProvider;
import '../services/message_crypto.dart';
import '../services/message_vault.dart';
import '../utils/client_request_id.dart';
import 'composer_provider.dart' show sendOutboxProvider;
import 'keys_provider.dart';

final messagesRepositoryProvider = Provider<MessagesRepository>(
  (ref) => MessagesRepository(ref.read(apiClientProvider)),
);

/// The reader's conversations, one tab's worth.
class ConversationListState {
  final List<Conversation> items;
  final String? cursor;
  final bool loadingFirstPage;
  final bool loadingMore;
  final String? error;

  const ConversationListState({
    this.items = const [],
    this.cursor,
    this.loadingFirstPage = true,
    this.loadingMore = false,
    this.error,
  });

  bool get isEmpty => !loadingFirstPage && error == null && items.isEmpty;

  ConversationListState copyWith({
    List<Conversation>? items,
    String? cursor,
    bool clearCursor = false,
    bool? loadingFirstPage,
    bool? loadingMore,
    String? error,
    bool clearError = false,
  }) =>
      ConversationListState(
        items: items ?? this.items,
        cursor: clearCursor ? null : (cursor ?? this.cursor),
        loadingFirstPage: loadingFirstPage ?? this.loadingFirstPage,
        loadingMore: loadingMore ?? this.loadingMore,
        error: clearError ? null : (error ?? this.error),
      );
}

class ConversationListNotifier extends StateNotifier<ConversationListState> {
  final MessagesRepository _repo;

  /// Opens each row's last message, so the list shows what was said rather
  /// than the ciphertext the server holds. Null in tests that draw no
  /// sealed messages.
  final MessageVault? _vault;

  /// Which conversations this list is. Narrowed by the server rather than
  /// here: filtering a page after it arrives gives short pages and a list
  /// that looks empty while there is more behind the cursor.
  final ConversationFilter filter;

  ConversationListNotifier(
    this._repo, {
    this.filter = ConversationFilter.all,
    MessageVault? vault,
  })  : _vault = vault,
        super(const ConversationListState()) {
    refresh();
  }

  /// Opens each row's last message on the device.
  ///
  /// The list used to print the body as the server sent it, which for a
  /// sealed message is `k2.` and a few hundred characters of base64. Opened
  /// offline: a `k2` envelope needs only this device's key, and fetching
  /// every conversation's keys to draw one line each is not worth it. What
  /// cannot be opened is marked unreadable and drawn as "Encrypted message",
  /// never as ciphertext.
  Future<List<Conversation>> _open(List<Conversation> rows) async {
    final opened = <Conversation>[];
    for (final row in rows) {
      final last = row.lastMessage;
      if (last == null || !SealedEnvelope.looksSealed(last.body)) {
        opened.add(row);
        continue;
      }
      final plain = await _vault?.openOffline(
        last.body,
        row.id,
        shares: last.keyShares,
      );
      opened.add(
        row.copyWith(
          lastMessage: last.copyWith(
            body: plain ?? '',
            encrypted: true,
            unreadable: plain == null,
          ),
        ),
      );
    }
    return opened;
  }

  Future<void> refresh() async {
    state = const ConversationListState();
    try {
      final page = await _repo.conversations(filter: filter);
      state = ConversationListState(
        items: await _open(page.items),
        cursor: page.nextCursor,
        loadingFirstPage: false,
      );
    } catch (error) {
      state = ConversationListState(
        loadingFirstPage: false,
        error: describeApiError(error, sessionIsLive: true),
      );
    }
  }

  Future<void> loadMore() async {
    final cursor = state.cursor;
    if (cursor == null || state.loadingMore || state.loadingFirstPage) return;

    state = state.copyWith(loadingMore: true);
    try {
      final page = await _repo.conversations(cursor: cursor, filter: filter);
      final more = await _open(page.items);
      state = state.copyWith(
        items: [...state.items, ...more],
        cursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        loadingMore: false,
      );
    } catch (error) {
      state = state.copyWith(
        loadingMore: false,
        error: describeApiError(error, sessionIsLive: true),
      );
    }
  }

  /// Drops a conversation the reader has removed from their list.
  ///
  /// Optimistic and not put back on failure: the request is a soft hide, the
  /// list is refreshed whenever the tab is opened, and a row springing back a
  /// second after it was swiped away is worse than one that reappears later.
  Future<String?> hide(Conversation conversation) async {
    state = state.copyWith(
      items: [
        for (final row in state.items)
          if (row.id != conversation.id) row,
      ],
    );
    try {
      await _repo.hide(conversation.id);
      return null;
    } catch (error) {
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// Puts a hidden conversation back in the reader's list. Off this one --
  /// the Hidden list -- at once, as [hide] does: a swiped row still in the
  /// list after its swipe is an error, not a pause.
  Future<String?> restore(Conversation conversation) async {
    state = state.copyWith(
      items: [
        for (final row in state.items)
          if (row.id != conversation.id) row,
      ],
    );
    try {
      await _repo.restore(conversation.id);
      return null;
    } catch (error) {
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// Pins or unpins one row where it is. The list puts pinned rows first
  /// when it draws them.
  void markPinned(String conversationId, DateTime? pinnedAt) {
    state = state.copyWith(
      items: [
        for (final row in state.items)
          row.id == conversationId
              ? row.copyWith(pin: true, pinnedAt: pinnedAt)
              : row,
      ],
    );
  }

  /// Clears the unread badge on one row, after it has been opened.
  void markRead(String conversationId) {
    state = state.copyWith(
      items: [
        for (final row in state.items)
          row.id == conversationId ? row.copyWith(unread: 0) : row,
      ],
    );
  }
}

/// Seals one message and sends it: the words, and the card for a link in
/// them.
///
/// The one place a message is sealed on its way out, so the thread and the
/// share sheet cannot come to disagree about what leaves the phone readable.
class MessageSender {
  final MessagesRepository _repo;
  final MessageVault _vault;

  MessageSender(this._repo, this._vault);

  /// Sends [text] to [conversationId] and answers the message as the reader
  /// should see it: the words, not the ciphertext, and whether it was sealed.
  Future<DirectMessage> send(
    String conversationId,
    String text, {
    List<PendingMedia> media = const [],
    String? replyToId,
    MessageLinkCard? linkCard,
    String? clientRequestId,
  }) async {
    // Sealed if both sides have published a key, and sent as it was written
    // if not. Never silently one when the reader was shown the other: the
    // bubble carries which it was.
    final sealed =
        text.isEmpty ? null : await _vault.seal(text, conversationId);
    // The card goes the way the words went. Sealed words with a card that
    // could not be sealed go without it: an open card would put the address
    // on the server, which is exactly what sealing the words was for.
    final card = text.isEmpty ? null : linkCard;
    final String? wireCard;
    if (card == null) {
      wireCard = null;
    } else if (sealed == null) {
      wireCard = card.encode();
    } else {
      wireCard = await _vault.seal(card.encode(), conversationId);
    }
    final sent = await _repo.send(
      conversationId,
      sealed ?? text,
      media: media,
      replyToId: replyToId,
      linkCard: wireCard,
      clientRequestId: clientRequestId,
    );
    return sent.copyWith(
      body: text,
      encrypted: sealed != null,
      linkCard: wireCard == null ? null : card,
    );
  }

  /// Delivers a send the queue has carried, perhaps across a process death:
  /// the words were queued unsealed, so sealing happens now, here, exactly as
  /// it would have the moment Send was pressed.
  ///
  /// [waiting] is the uploads still running in the composer when Send was
  /// pressed, by file path. One is taken rather than fought for; one that
  /// never lands is uploaded from the file it came from; one whose file is
  /// gone is gone, and the message goes without it. A view-once attachment
  /// never rides the public bucket at all: it is uploaded to the private one
  /// here, from its file, on every attempt.
  Future<DirectMessage> deliver(
    OutboxSend queued, {
    Map<String, Future<PendingMedia?>> waiting = const {},
    FeedRepository? publicUploads,
  }) async {
    if (queued.once != null) {
      final upload = await _repo.uploadOnce(queued.once!);
      final sent = await _repo.send(
        queued.conversationId!,
        '',
        once: upload,
        replyToId: queued.replyToId,
        clientRequestId: queued.id,
      );
      return sent.copyWith(body: '');
    }

    final settled = <PendingMedia>[];
    for (final item in queued.media) {
      if (item.isReady) {
        settled.add(item);
        continue;
      }
      var done = await _settle(waiting[item.path]);
      done ??= await _uploadFromDisk(item, publicUploads);
      if (done != null && done.isReady) {
        settled.add(done);
      } else {
        AppLog.instance.error(
          'messages',
          'Attachment ${item.path} is gone; the message goes without it.',
        );
      }
    }

    // The card was encoded when the words were; it is checked against the
    // words again, then sealed -- or dropped, with unsealed words -- by the
    // same send that seals the words.
    final card = queued.linkCard == null
        ? null
        : MessageLinkCard.tryDecode(queued.linkCard!, body: queued.content);
    return send(
      queued.conversationId!,
      queued.content,
      media: settled,
      replyToId: queued.replyToId,
      linkCard: card,
      clientRequestId: queued.id,
    );
  }

  /// Awaiting a handed upload is enough; it was made to settle to null rather
  /// than throw.
  Future<PendingMedia?> _settle(Future<PendingMedia?>? upload) async {
    if (upload == null) return null;
    try {
      return await upload;
    } on Object {
      return null;
    }
  }

  /// Uploads an attachment from its file, for a send whose upload never
  /// finished -- queued mid-flight and resumed, or picked up after a kill.
  /// A file the system wiped from cache fails honestly, as it already did in
  /// the composer's tray.
  Future<PendingMedia?> _uploadFromDisk(
    PendingMedia item,
    FeedRepository? publicUploads,
  ) async {
    final uploads = publicUploads;
    if (uploads == null || !File(item.path).existsSync()) return null;
    try {
      return await uploads.uploadMedia(item);
    } on Object catch (error) {
      AppLog.instance.error('messages', 'Attachment ${item.path}: $error');
      return null;
    }
  }
}

/// One per tab, so All and Unread each keep their own page and cursor.
final conversationListProvider = StateNotifierProvider.family<
    ConversationListNotifier,
    ConversationListState,
    ConversationFilter>((ref, filter) {
  return ConversationListNotifier(
    ref.read(messagesRepositoryProvider),
    filter: filter,
    vault: ref.read(messageVaultProvider),
  );
});

/// Reloads both tabs, and the badge with them.
///
/// The two lists are separate notifiers that each load once, when their tab is
/// first looked at. That is what made a conversation appear under Unread and
/// not under All: Unread was fetched a minute later than All and had seen the
/// message that arrived in between. Nothing that changes what either list
/// should hold may refresh only the tab it happened on.
Future<void> refreshConversations(WidgetRef ref) async {
  await Future.wait([
    for (final filter in ConversationFilter.values)
      if (filter == ConversationFilter.all ||
          ref.exists(conversationListProvider(filter)))
        ref.read(conversationListProvider(filter).notifier).refresh(),
  ]);
  ref.invalidate(unreadConversationsProvider);
}

/// How many chats, conversations and community chats together, the reader
/// can pin. The server holds the same number (api/src/modules/messages/
/// pins.ts) and refuses a sixth either way.
const maxPinnedChats = 5;

/// Pins [conversation] to the top of the reader's list, or unpins it, and
/// answers with what went wrong, if anything.
///
/// At once in [shown], the list it was pinned from, and put back if the
/// server says no. The other lists are read again afterwards, out of sight,
/// rather than redrawn from under the reader.
Future<String?> setConversationPinned(
  WidgetRef ref,
  ConversationFilter shown,
  Conversation conversation,
  bool pinned,
) async {
  final list = ref.read(conversationListProvider(shown).notifier);
  list.markPinned(conversation.id, pinned ? DateTime.now() : null);
  try {
    await ref.read(messagesRepositoryProvider).setPinned(
          conversation.id,
          pinned,
        );
  } catch (error) {
    list.markPinned(conversation.id, conversation.pinnedAt);
    return describeApiError(error, sessionIsLive: true);
  }
  for (final filter in ConversationFilter.values) {
    if (filter != shown && ref.exists(conversationListProvider(filter))) {
      unawaited(ref.read(conversationListProvider(filter).notifier).refresh());
    }
  }
  return null;
}

/// Everybody in a group, for its info page. Kept fresh by the
/// `conversation.updated` event (realtime_provider).
final groupMembersProvider =
    FutureProvider.autoDispose.family<List<GroupMember>, String>(
  (ref, conversationId) =>
      ref.read(messagesRepositoryProvider).members(conversationId),
);

/// How many conversations hold something unread, and how many joined,
/// unmuted community chats have something new. Drives the tab's badge.
///
/// The community chats' share is best effort: a failure there costs the
/// badge their part, not the direct messages' count with it.
final unreadConversationsProvider = FutureProvider<int>((ref) async {
  final direct = await ref.read(messagesRepositoryProvider).unreadCount();
  var chats = 0;
  try {
    chats = await ref.read(communityChatsRepositoryProvider).unreadChats();
  } catch (_) {
    // Left out until the next read.
  }
  return direct + chats;
});

/// One thread.
class ThreadState {
  /// Oldest last: a chat is drawn from the bottom up, so this is the order the
  /// reversed list wants and no screen has to reverse it again.
  final List<DirectMessage> messages;
  final List<MessagePerson> people;
  final String? cursor;
  final bool loadingFirstPage;
  final bool loadingMore;
  final String? error;

  /// Whether the reader has silenced this conversation.
  final bool muted;

  /// How far the reader had read when the thread was opened.
  ///
  /// Captured once, from the first page, and never moved while the screen is
  /// open: opening a thread marks it read, and a divider that chased the read
  /// mark would vanish the moment it appeared.
  final DateTime? readUpTo;

  /// Who is writing right now, if anyone. Lapses on its own -- see
  /// [ThreadNotifier.otherTyping].
  final String? typing;

  /// A group's own details: its name, and what the reader may do in it.
  /// Null for a conversation between two people.
  final GroupSummary? group;

  /// The reader is no longer in this group: they were taken out of it while
  /// it was open.
  final bool removed;

  const ThreadState({
    this.messages = const [],
    this.people = const [],
    this.cursor,
    this.loadingFirstPage = true,
    this.loadingMore = false,
    this.error,
    this.muted = false,
    this.readUpTo,
    this.typing,
    this.group,
    this.removed = false,
  });

  bool get isGroup => group != null;

  /// Whether the reader may write here. Everybody may in a conversation
  /// between two; in a group, everybody but a spectator.
  bool get canWrite => !removed && (group?.role.canWrite ?? true);

  /// The first message the reader had not seen when they opened the thread,
  /// which is where "New messages" goes; null when there is nowhere useful to
  /// put it.
  ///
  /// Only somebody else's messages count -- your own were never unread. And
  /// never the very first message loaded: a divider above everything says
  /// nothing that the thread being new does not already say.
  String? firstUnreadFor(String me) {
    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      if (message.senderId == me) continue;
      final unread = readUpTo == null || message.createdAt.isAfter(readUpTo!);
      if (!unread) continue;
      return i == 0 ? null : message.id;
    }
    return null;
  }

  bool get isEmpty => !loadingFirstPage && error == null && messages.isEmpty;

  /// The message [message] answers, or null.
  ///
  /// Resolved here rather than sent by the server, and that is the whole
  /// design: a direct message is sealed before it leaves the phone, so the
  /// server holds ciphertext and could not quote it even if it wanted to.
  /// This list is already decrypted.
  ///
  /// Null also covers a message older than the pages loaded so far. A quote
  /// this cannot resolve is drawn as a quiet placeholder rather than left
  /// blank, because a reply to nothing reads as a bug.
  DirectMessage? answered(DirectMessage message) {
    final id = message.replyToId;
    if (id == null) return null;
    for (final other in messages) {
      if (other.id == id) return other;
    }
    return null;
  }

  ThreadState copyWith({
    List<DirectMessage>? messages,
    List<MessagePerson>? people,
    String? cursor,
    bool clearCursor = false,
    bool? loadingFirstPage,
    bool? loadingMore,
    String? error,
    bool clearError = false,
    bool? muted,
    String? typing,
    bool clearTyping = false,
    GroupSummary? group,
    bool? removed,
  }) =>
      ThreadState(
        messages: messages ?? this.messages,
        people: people ?? this.people,
        cursor: clearCursor ? null : (cursor ?? this.cursor),
        loadingFirstPage: loadingFirstPage ?? this.loadingFirstPage,
        loadingMore: loadingMore ?? this.loadingMore,
        error: clearError ? null : (error ?? this.error),
        muted: muted ?? this.muted,
        readUpTo: readUpTo,
        typing: clearTyping ? null : (typing ?? this.typing),
        group: group ?? this.group,
        removed: removed ?? this.removed,
      );
}

class ThreadNotifier extends StateNotifier<ThreadState> {
  final MessagesRepository _repo;
  final MessageVault _vault;
  final String _conversationId;

  /// The send queue this thread hands its messages to, when it runs with
  /// one. The queue holds the words as written, retries them on its own,
  /// survives the app being killed, and never asks a server for the id of a
  /// message it already carries.
  ///
  /// Null keeps the old inline send -- a message is sealed and posted while
  /// the reader watches -- for tests that run a thread on its own.
  final SendOutbox? _outbox;

  /// Called once the server has the conversation as read, so the tab's
  /// count can drop: reading a conversation used to leave the badge where
  /// it was until something else happened to refresh it.
  final void Function()? _onRead;

  ThreadNotifier(
    this._repo,
    this._vault,
    this._conversationId, {
    void Function()? onRead,
    SendOutbox? outbox,
  })  : _onRead = onRead,
        _outbox = outbox,
        super(const ThreadState()) {
    refresh();
  }

  /// Opens whatever in a page was sealed.
  ///
  /// Everything written before this existed, and everything from somebody
  /// whose app has no key yet, is plain and passes through unchanged. A
  /// message that is sealed and cannot be opened says so rather than showing
  /// its ciphertext, which is unreadable either way but frightening on top.
  ///
  /// One this device was never sealed for -- it did not exist yet, or its
  /// key was lost -- is asked for: a device that can open it seals its key
  /// for this one, and it reads "Waiting for this message" until then.
  Future<List<DirectMessage>> _open(List<DirectMessage> messages) async {
    final opened = <DirectMessage>[];
    final ask = <String>[];
    bool? answerable;
    for (final message in messages) {
      if (!SealedEnvelope.looksSealed(message.body)) {
        opened.add(await _withCard(message));
        continue;
      }
      final plain = await _vault.open(
        message.body,
        _conversationId,
        shares: message.keyShares,
      );
      final waiting = plain == null &&
          !message.sending &&
          MessageVault.canAskFor(message.body, message.createdAt) &&
          (answerable ??= await _vault.canBeAnswered());
      if (waiting) ask.add(message.id);
      opened.add(
        await _withCard(
          message.copyWith(
            body: plain ?? 'This message cannot be read on this device.',
            encrypted: true,
            unreadable: plain == null,
            awaitingKey: waiting,
          ),
        ),
      );
    }
    if (ask.isNotEmpty) unawaited(_vault.requestKeys(_conversationId, ask));
    return opened;
  }

  /// Opens again the messages that were waiting for a key, now that one of
  /// this reader's requests has been answered.
  ///
  /// The newest page is read again for its shares, and only messages that
  /// were waiting are touched -- the thread is not emptied and redrawn, so
  /// nothing blinks under the reader.
  Future<void> keysArrived() async {
    if (state.loadingFirstPage) return;
    if (!state.messages.any((m) => m.awaitingKey)) return;
    try {
      final page = await _repo.messages(_conversationId);
      final fetched = {for (final m in page.items) m.id: m};
      final reopened = <String, DirectMessage>{};
      for (final held in state.messages) {
        final fresh = fetched[held.id];
        if (!held.awaitingKey || fresh == null || fresh.keyShares.isEmpty) {
          continue;
        }
        final plain = await _vault.open(
          fresh.body,
          _conversationId,
          shares: fresh.keyShares,
        );
        if (plain == null) continue;
        reopened[held.id] = await _withCard(
          fresh.copyWith(
            body: plain,
            encrypted: true,
            unreadable: false,
            awaitingKey: false,
          ),
        );
      }
      if (reopened.isEmpty) return;
      state = state.copyWith(
        messages: [
          for (final m in state.messages) reopened[m.id] ?? m,
        ],
      );
    } catch (_) {
      // Still waiting; the next look asks again.
    }
  }

  /// [message] with its link card opened and checked, when it has one.
  ///
  /// The card is the sender's word about a page, and is read as such: it has
  /// to point at a link the words themselves show, or it is dropped. One
  /// that arrived open beside sealed words was not made by this app -- the
  /// server refuses that pair -- and is dropped too.
  Future<DirectMessage> _withCard(DirectMessage message) async {
    final cardRaw = message.linkCardRaw;
    if (cardRaw == null || message.unreadable) return message;
    final sealed = SealedEnvelope.looksSealed(cardRaw);
    if (message.encrypted && !sealed) return message;
    final json = sealed
        ? await _vault.open(
            cardRaw,
            _conversationId,
            shares: message.keyShares,
            card: true,
          )
        : cardRaw;
    if (json == null) return message;
    final card = MessageLinkCard.tryDecode(json, body: message.body);
    return card == null ? message : message.copyWith(linkCard: card);
  }

  Future<void> refresh() async {
    state = const ThreadState();
    try {
      final page = await _repo.messages(_conversationId);
      state = ThreadState(
        // The server answers newest first, because that is what a cursor over
        // "most recent" has to do. The screen reads oldest first.
        messages: await _open(page.items.reversed.toList()),
        people: page.people,
        cursor: page.nextCursor,
        loadingFirstPage: false,
        muted: page.muted,
        readUpTo: page.lastReadAt,
        group: page.group,
      );
      await _markRead();
    } catch (error) {
      state = ThreadState(
        loadingFirstPage: false,
        error: describeApiError(error, sessionIsLive: true),
      );
    }
  }

  /// Picks up whatever arrived while the screen was open.
  ///
  /// Not [refresh]: that empties the list and shows a spinner, which on a
  /// thread somebody is reading is a screen that blinks every time the other
  /// person types. This asks for the newest page and appends only what is not
  /// already held, so the view does not move and nothing is duplicated.
  Future<void> pullNewest() async {
    if (state.loadingFirstPage) return;
    try {
      final page = await _repo.messages(_conversationId);
      // The bubble drawn for a queued send carries the id the send was
      // minted with, and the server row that replaces it comes back with
      // the same id. Matching on it as well as the id keeps the echo of a
      // message this thread drew from being appended beside it.
      final knownIds = {for (final m in state.messages) m.id};
      final knownClientIds = {
        for (final m in state.messages)
          if (m.clientRequestId != null) m.clientRequestId!,
      };
      final fresh = await _open([
        for (final message in page.items.reversed)
          if (!knownIds.contains(message.id) &&
              !knownClientIds.contains(message.clientRequestId))
            message,
      ]);
      // A group's name, its members and the reader's place in it can change
      // with nothing new said -- a role given, a hand put down -- so they are
      // taken from every page, not only one that brought messages.
      if (page.group != null) {
        state = state.copyWith(group: page.group, people: page.people);
      }
      if (fresh.isEmpty) return;

      // Whoever was typing has sent it. The dots go now rather than lapsing a
      // few seconds after their message is already on screen.
      final typer = state.typing;
      final sent = typer != null && fresh.any((m) => m.senderId == typer);
      if (sent) _typingLapse?.cancel();
      state = state.copyWith(
        messages: [...state.messages, ...fresh],
        clearTyping: sent,
      );
      await _markRead();
    } catch (error) {
      // Taken out of the group: the server no longer shows it to the
      // reader. Anything else is nothing to say -- the message is still on
      // the server and the next refresh or reopen will find it.
      if (state.isGroup &&
          error is DioException &&
          error.response?.statusCode == 404) {
        state = state.copyWith(removed: true);
      }
    }
  }

  /// Reads further back. In a thread that is upwards, not downwards.
  Future<void> loadMore() async {
    final cursor = state.cursor;
    if (cursor == null || state.loadingMore || state.loadingFirstPage) return;

    state = state.copyWith(loadingMore: true);
    try {
      final page = await _repo.messages(_conversationId, cursor: cursor);
      state = state.copyWith(
        messages: [
          ...await _open(page.items.reversed.toList()),
          ...state.messages,
        ],
        cursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        loadingMore: false,
      );
    } catch (error) {
      state = state.copyWith(
        loadingMore: false,
        error: describeApiError(error, sessionIsLive: true),
      );
    }
  }

  /// Says something.
  ///
  /// On screen before it is anywhere else: the bubble is drawn the moment
  /// Send is pressed, and the words -- as written, unsealed -- go into the
  /// send queue with it, alongside whatever uploads were still running. The
  /// queue seals and posts the message when its turn comes, keeps trying
  /// while the connection is bad, and survives the app being killed. The
  /// thread hears back twice: [delivered] when the message exists, and
  /// [sendGaveUp] if the queue ever stops trying. A chat that sits still
  /// until a round trip completes is a chat that feels broken on a slow
  /// connection.
  ///
  /// Null [outbox] on the thread keeps the old inline send, where the
  /// sealing and posting happen here while the reader watches.
  Future<void> send(
    String body, {
    required String senderId,
    List<PendingMedia> media = const [],
    String? replyToId,
    MessageLinkCard? linkCard,
    Future<MessageLinkCard?>? linkCardLater,
    Map<String, Future<PendingMedia?>> uploads = const {},
  }) async {
    final text = body.trim();
    // A picture with no words is a message; an empty box is not.
    if (text.isEmpty && media.isEmpty) return;
    // A card is for a link in the words, and goes nowhere without them.
    var card = text.isEmpty ? null : linkCard;

    // The id every attempt of this send carries, so a server that has
    // answered before answers again with the same message rather than
    // writing a second one. It is also the placeholder's id, so the row the
    // queue's answer replaces is always the row that was drawn.
    final clientId = clientRequestId();
    final placeholder = DirectMessage(
      id: clientId,
      body: text,
      senderId: senderId,
      createdAt: DateTime.now(),
      sending: true,
      replyToId: replyToId,
      // Shown from the local file while it goes up, so the bubble is not an
      // empty box for the length of the upload.
      media: media.map((item) => item.asPlaceholder).toList(),
      linkCard: card,
    );
    state = state.copyWith(messages: [...state.messages, placeholder]);

    // A card still being read when Send was pressed is waited for, briefly,
    // with the bubble already on screen. Sending without it used to be the
    // rule, and pasting a link and sending at once -- which is how links are
    // sent -- never carried a card at all. The wait is spent before the
    // queue is handed the send, so what it carries is final.
    if (card == null && linkCardLater != null && text.isNotEmpty) {
      try {
        card = await linkCardLater.timeout(cardWait);
      } catch (_) {
        card = null;
      }
      if (card != null) {
        _replace(placeholder.id, placeholder.copyWith(linkCard: card));
      }
    }

    final send = OutboxSend(
      id: clientId,
      content: text,
      media: List.of(media),
      conversationId: _conversationId,
      replyToId: replyToId,
      linkCard: card?.encode(),
      createdAt: DateTime.now(),
    );

    final outbox = _outbox;
    if (outbox != null) {
      await outbox.enqueue(send, uploads: uploads);
      return;
    }

    try {
      final sent = await MessageSender(_repo, _vault).send(
        _conversationId,
        text,
        media: media,
        replyToId: replyToId,
        linkCard: card,
        clientRequestId: clientId,
      );
      _replace(placeholder.id, sent);
    } catch (_) {
      _replace(
        placeholder.id,
        placeholder.copyWith(sending: false, failed: true),
      );
    }
  }

  /// The longest a message waits for its link card before going without one.
  /// About what a slow page takes; a dead one is not worth holding a message
  /// for longer.
  static const cardWait = Duration(seconds: 4);

  /// Sends a voice note.
  ///
  /// A voice note is recorded and sent in one go -- there is no box for it
  /// to wait in -- so it arrives here as its own message and rides the same
  /// queue as every other one: the bubble appears at once and plays from the
  /// file on this phone, and the recording is uploaded from its file when
  /// the queue reaches the send. [send] draws that bubble, so this is just
  /// a message whose words are empty.
  ///
  /// Null [outbox] on the thread keeps the old inline send, where [upload]
  /// puts the recording on the public bucket while the reader watches.
  Future<void> sendVoice(
    PendingMedia recording, {
    required String senderId,
    Future<PendingMedia> Function(PendingMedia recording)? upload,
    String? replyToId,
  }) async {
    if (_outbox != null) {
      await send(
        '',
        senderId: senderId,
        media: [recording],
        replyToId: replyToId,
      );
      return;
    }

    final placeholder = DirectMessage(
      id: clientRequestId(),
      body: '',
      senderId: senderId,
      createdAt: DateTime.now(),
      sending: true,
      replyToId: replyToId,
      media: [recording.asPlaceholder],
    );
    state = state.copyWith(messages: [...state.messages, placeholder]);

    try {
      final uploaded = upload == null ? recording : await upload(recording);
      final sent = await _repo.send(
        _conversationId,
        '',
        media: [uploaded],
        replyToId: replyToId,
      );
      _replace(placeholder.id, sent.copyWith(body: ''));
    } catch (_) {
      // Kept, so retrying sends the recording rather than an empty message.
      _resend[placeholder.id] = () => sendVoice(
            recording,
            senderId: senderId,
            upload: upload,
            replyToId: replyToId,
          );
      _replace(
        placeholder.id,
        placeholder.copyWith(sending: false, failed: true),
      );
    }
  }

  /// Sends a photo, clip or voice note to be opened once by each person it
  /// goes to, and deleted from the server after.
  ///
  /// Uploaded to the private bucket, not the public one every other
  /// attachment goes to: the file must have no address anybody could keep.
  /// The bubble is a placeholder from the start -- the sender cannot open
  /// what they sent either.
  Future<void> sendOnce(
    PendingMedia pending, {
    required String senderId,
    String? replyToId,
  }) async {
    final outbox = _outbox;
    if (outbox != null) {
      final clientId = clientRequestId();
      state = state.copyWith(messages: [
        ...state.messages,
        DirectMessage(
          id: clientId,
          body: '',
          senderId: senderId,
          createdAt: DateTime.now(),
          sending: true,
          replyToId: replyToId,
          once: ViewOnce(
            kind: pending.kind,
            duration: pending.duration,
            waveform: pending.waveform,
            localPath: pending.path,
          ),
        ),
      ]);
      await outbox.enqueue(OutboxSend(
        id: clientId,
        content: '',
        conversationId: _conversationId,
        replyToId: replyToId,
        once: pending,
        createdAt: DateTime.now(),
      ));
      return;
    }

    final placeholder = DirectMessage(
      id: clientRequestId(),
      body: '',
      senderId: senderId,
      createdAt: DateTime.now(),
      sending: true,
      replyToId: replyToId,
      once: ViewOnce(
        kind: pending.kind,
        duration: pending.duration,
        waveform: pending.waveform,
        localPath: pending.path,
      ),
    );
    state = state.copyWith(messages: [...state.messages, placeholder]);

    try {
      final upload = await _repo.uploadOnce(pending);
      final sent = await _repo.send(
        _conversationId,
        '',
        replyToId: replyToId,
        once: upload,
      );
      _replace(placeholder.id, sent);
    } catch (_) {
      _resend[placeholder.id] = () => sendOnce(
            pending,
            senderId: senderId,
            replyToId: replyToId,
          );
      _replace(
        placeholder.id,
        placeholder.copyWith(sending: false, failed: true),
      );
    }
  }

  /// Opens a view-once message, for the one time it can be.
  ///
  /// Marked opened once the server has said anything about it: it records
  /// the open before it answers, and one it refuses (410) was opened or
  /// deleted already. Not when the request never got there -- a dropped
  /// connection is no reason to lock somebody out of what they never saw.
  Future<OpenedOnce> openOnce(DirectMessage message) async {
    final once = message.once;
    try {
      final opened = await _repo.openOnce(_conversationId, message.id);
      if (once != null) {
        _replace(
          message.id,
          message.copyWith(once: once.copyWith(opened: true)),
        );
      }
      return opened;
    } on DioException catch (error) {
      if (once != null && error.response?.statusCode == 410) {
        _replace(
          message.id,
          message.copyWith(once: once.copyWith(opened: true, gone: true)),
        );
      }
      rethrow;
    }
  }

  /// Somebody opened one of the reader's view-once messages. Counted here:
  /// the event says which, and nothing more.
  void onceOpened(String messageId) {
    for (final message in state.messages) {
      final once = message.once;
      if (message.id != messageId || once == null) continue;
      _replace(
        messageId,
        message.copyWith(
          once: once.copyWith(
            openedCount: (once.openedCount + 1).clamp(0, once.recipients),
          ),
        ),
      );
      return;
    }
  }

  /// A spectator asks to write, or stops asking.
  Future<String?> setHandRaised(bool raised) async {
    final group = state.group;
    if (group == null) return null;
    try {
      await _repo.setHandRaised(_conversationId, raised);
      state = state.copyWith(group: group.copyWith(handRaised: raised));
      return null;
    } catch (error) {
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// How to send again a failed message that was more than its words. A
  /// voice note's words are empty, and retrying those sent nothing at all.
  /// Only the inline send keeps this: a send the queue carried is retried
  /// from [_failedSends], which holds the whole send, not a way to redo it.
  final Map<String, Future<void> Function()> _resend = {};

  /// The sends the queue gave up on, by the id of the bubble that says so.
  /// Held so Retry can hand the exact send back -- words, attachments, card,
  /// and the id the server would already answer for -- rather than send a
  /// second message.
  final Map<String, OutboxSend> _failedSends = {};

  /// The queue says the message it carried [clientId] now exists: its row
  /// takes the server's place, clock and all gone.
  void delivered(String clientId, DirectMessage sent) {
    _failedSends.remove(clientId);
    _replace(clientId, sent);
  }

  /// The queue has stopped trying on [send]. Its row stops its clock and
  /// owns its failure, with the Retry that hands the send back to the queue.
  void sendGaveUp(OutboxSend send) {
    DirectMessage? row;
    for (final message in state.messages) {
      if (message.id == send.id) row = message;
    }
    if (row == null) return;
    _failedSends[send.id] = send;
    _replace(send.id, row.copyWith(sending: false, failed: true));
  }

  /// Sends a failed message again, from the bubble that says it failed.
  ///
  /// A message the queue carried goes back to it exactly as it was written,
  /// under the same id -- whatever the trouble was, the server answers a
  /// repeat with the one message, never a second copy. Inline sends retry
  /// as they always did: text only, except for a voice note, because other
  /// attachments were uploaded against the failed attempt and their local
  /// files may be gone, so a retry that promised to resend them could
  /// silently drop them.
  Future<void> retry(DirectMessage message) async {
    final queued = _failedSends.remove(message.id);
    if (queued != null) {
      _replace(
        message.id,
        message.copyWith(sending: true, failed: false),
      );
      await _outbox!.enqueue(queued);
      return;
    }
    final again = _resend.remove(message.id);
    if (again != null) {
      _drop(message.id);
      await again();
      return;
    }
    // A bubble that is gone was taken back, and nothing it said goes out.
    if (!state.messages.any((m) => m.id == message.id)) return;
    _drop(message.id);
    // Still an answer to the same message. Without this a failed reply came
    // back as a loose remark, and the thread stopped making sense.
    await send(
      message.body,
      senderId: message.senderId,
      replyToId: message.replyToId,
      linkCard: message.linkCard,
    );
  }

  /// Fills in the ticks after the other side has read up to here.
  ///
  /// Local, and no fetch: the server already said what happened, and asking
  /// it again would empty the list and blink a thread somebody is reading.
  /// Only the reader's own bubbles change -- "seen" is about whether the
  /// other person has looked, and their own messages were never unseen.
  void markSeenByOther(String me) {
    if (!state.messages.any((m) => m.senderId == me && !m.seen)) return;
    state = state.copyWith(
      messages: [
        for (final message in state.messages)
          message.senderId == me && !message.seen
              ? message.copyWith(seen: true)
              : message,
      ],
    );
  }

  /// Takes a message the other side withdrew off the screen.
  ///
  /// Also local. A message that stays put until the thread is reopened was
  /// not really deleted.
  void withdrawn(String messageId) {
    if (!state.messages.any((m) => m.id == messageId)) return;
    _drop(messageId);
  }

  /// Silences this conversation, or unsilences it.
  Future<String?> setMuted(bool muted) async {
    try {
      await _repo.setMuted(_conversationId, muted);
      state = state.copyWith(muted: muted);
      return null;
    } catch (error) {
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// Blocks the other person. The server hides the thread with it.
  Future<String?> blockOther() async {
    try {
      await _repo.blockOther(_conversationId);
      return null;
    } catch (error) {
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// Removes one of the reader's own messages.
  Future<String?> remove(DirectMessage message) async {
    // A message that never reached the server is dropped rather than deleted
    // -- and taken out of the queue with it, so nothing delivers a message
    // its sender has taken back.
    if (message.failed || message.sending) {
      _drop(message.id);
      _failedSends.remove(message.id);
      final outbox = _outbox;
      if (outbox != null) unawaited(outbox.forget(message.id));
      return null;
    }
    final kept = state.messages;
    _drop(message.id);
    try {
      await _repo.remove(message.id);
      return null;
    } catch (error) {
      state = state.copyWith(messages: kept);
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// How long "is typing" lasts after the last sign of it. The other side
  /// sends one every [typingEvery] while their box changes, so this outlives
  /// one gap and lapses after a pause, with no "stopped" message to lose.
  static const typingLapse = Duration(seconds: 6);

  /// The most often this reader tells the other side they are typing.
  static const typingEvery = Duration(seconds: 3);

  Timer? _typingLapse;
  DateTime? _lastTypingSent;

  /// The socket said [userId] is writing in this thread.
  void otherTyping(String userId) {
    _typingLapse?.cancel();
    state = state.copyWith(typing: userId);
    _typingLapse = Timer(typingLapse, () {
      if (mounted) state = state.copyWith(clearTyping: true);
    });
  }

  /// Tells the other side the reader is writing -- at most every
  /// [typingEvery], however fast they type. Fire and forget: a lost "is
  /// typing" is not worth a word to anybody.
  Future<void> sendTyping({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final last = _lastTypingSent;
    if (last != null && at.difference(last) < typingEvery) return;
    _lastTypingSent = at;
    try {
      await _repo.typing(_conversationId);
    } catch (_) {}
  }

  /// Reacts to [message] with [emoji], replacing the reader's previous
  /// reaction to it. On screen at once and put back if the server refuses;
  /// returns what to tell the reader then, or null.
  Future<String?> react(
    DirectMessage message,
    String emoji, {
    required String me,
  }) async {
    if (message.sending || message.failed) return null;
    final before = _reactionsOf(message.id);
    if (before == null) return null;
    _setReactions(message.id, [
      for (final r in before)
        if (r.userId != me) r,
      MessageReaction(userId: me, emoji: emoji),
    ]);
    try {
      await _repo.react(_conversationId, message.id, emoji);
      return null;
    } catch (error) {
      _setReactions(message.id, before);
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// Takes the reader's reaction off [message].
  Future<String?> unreact(DirectMessage message, {required String me}) async {
    final before = _reactionsOf(message.id);
    if (before == null || !before.any((r) => r.userId == me)) return null;
    _setReactions(message.id, [
      for (final r in before)
        if (r.userId != me) r,
    ]);
    try {
      await _repo.unreact(_conversationId, message.id);
      return null;
    } catch (error) {
      _setReactions(message.id, before);
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// A heart, or no heart: what a double tap on a message does.
  Future<String?> toggleHeart(DirectMessage message, {required String me}) {
    final current = _reactionsOf(message.id);
    final hearted = current != null &&
        current.any((r) => r.userId == me && r.emoji == '❤️');
    return hearted ? unreact(message, me: me) : react(message, '❤️', me: me);
  }

  /// The socket said a message's reactions changed. Reads them and applies
  /// them in place -- no page refetch, so the thread does not blink.
  Future<void> reactionsChanged(String messageId) async {
    if (_reactionsOf(messageId) == null) return;
    try {
      final reactions = await _repo.reactions(_conversationId, messageId);
      _setReactions(messageId, reactions);
    } catch (_) {
      // Stale until the thread is next read; not worth a word.
    }
  }

  List<MessageReaction>? _reactionsOf(String id) {
    for (final m in state.messages) {
      if (m.id == id) return m.reactions;
    }
    return null;
  }

  void _setReactions(String id, List<MessageReaction> reactions) {
    state = state.copyWith(
      messages: [
        for (final m in state.messages)
          m.id == id ? m.copyWith(reactions: reactions) : m,
      ],
    );
  }

  @override
  void dispose() {
    _typingLapse?.cancel();
    super.dispose();
  }

  Future<void> _markRead() async {
    try {
      await _repo.markRead(_conversationId);
      _onRead?.call();
    } catch (_) {
      // Not worth a message. The badge is stale for a moment and corrects
      // itself the next time the list is read.
    }
  }

  void _replace(String id, DirectMessage next) {
    state = state.copyWith(
      messages: [for (final m in state.messages) m.id == id ? next : m],
    );
  }

  void _drop(String id) {
    state = state.copyWith(
      messages: [
        for (final m in state.messages)
          if (m.id != id) m,
      ],
    );
  }
}

// Typed in full: the thread reads the send queue, and the queue's wiring
// reads the thread, and an inference cycle between the two providers would
// otherwise stop both from being typed at all.
final StateNotifierProviderFamily<ThreadNotifier, ThreadState, String>
    threadProvider =
    StateNotifierProvider.family<ThreadNotifier, ThreadState, String>(
  (ref, conversationId) => ThreadNotifier(
    ref.read(messagesRepositoryProvider),
    ref.read(messageVaultProvider),
    conversationId,
    onRead: () => ref.invalidate(unreadConversationsProvider),
    outbox: ref.read(sendOutboxProvider),
  ),
);
