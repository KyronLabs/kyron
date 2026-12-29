import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/composer_model.dart';
import 'package:kyron_app/models/feed_post.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:kyron_app/services/send_outbox.dart';

void main() {
  test('signed music retains trim and lyrics without storing a URL', () {
    const ref = 'v6:9999:30:1';
    final now = DateTime(2026, 12, 29);
    final draft = ComposerDraft(
      content: '',
      music: MusicClip.read(ref),
      createdAt: now,
      updatedAt: now,
    );
    final saved = ComposerDraft.fromMap(draft.toMap());
    expect(saved.hasContent, isTrue);
    final send = OutboxSend(
      id: 'music',
      content: '',
      media: const [],
      music: saved.music,
      createdAt: now,
    );
    final retry = OutboxSend.fromJson(send.toJson());
    expect(retry.music?.toJson(), ref);
    final post = FeedPost.fromJson({
      'id': 'music',
      'author': {'id': 'artist'},
      'music': retry.music!.toJson(),
    });
    final clip = post.copyWith(liked: true).music!;
    expect(clip.provider, MusicProvider.vk);
    expect(clip.offset, 30);
    expect(clip.lyrics, isTrue);
    expect(clip.toJson(), ref);
  });

  test('a music-only draft survives storage, retries and feed updates', () {
    const clip = MusicClip(0, offset: 15, lyrics: true);
    final now = DateTime(2026, 12, 18);
    final draft = ComposerDraft(
      content: '',
      music: clip,
      createdAt: now,
      updatedAt: now,
    );
    final restored = ComposerDraft.fromMap(draft.toMap());
    expect(restored.hasContent, isTrue);
    expect(restored.music?.toJson(), clip.toJson());
    final send = OutboxSend(
      id: 'one',
      content: '',
      media: const [],
      music: restored.music,
      createdAt: now,
    );
    final retry = OutboxSend.fromJson(send.toJson());
    expect(retry.music?.toJson(), clip.toJson());
    final post = FeedPost.fromJson({
      'id': 'one',
      'author': {'id': 'artist'},
      'music': retry.music!.toJson(),
    });
    expect(post.copyWith(liked: true).music?.toJson(), clip.toJson());
  });
}
