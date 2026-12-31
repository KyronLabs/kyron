import '../services/music_delivery.dart';
import 'package:dio/dio.dart';
import '../models/lyric_timeline.dart';
import 'dart:ui' as ui;
import '../services/video_stage.dart';
import '../providers/preferences_provider.dart';
import '../providers/video_settings_provider.dart';
import 'note_marker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/api_client_provider.dart';
import 'dart:async';
import 'package:flutter/scheduler.dart';
import 'dart:math' as math;

import 'package:visibility_detector/visibility_detector.dart';
import '../models/music_clip.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/current_user_provider.dart';
import 'kyron_app_bar.dart';
import 'hairline.dart';
import 'list_controls.dart';
import 'package:flutter/material.dart';
import 'package:kyron_app/widgets/kyron_progress_bar.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

const _audio = MethodChannel('so.kyron.app/vinyl');
const _rate = 24000;
const _length = 30 * _rate;

const _titleStyle = TextStyle(
  fontSize: TypographyTokens.fontSize3,
  fontWeight: FontWeight.w700,
);

TextStyle _artistStyle(BuildContext context) => TextStyle(
      fontSize: TypographyTokens.fontSize2,
      fontWeight: FontWeight.w400,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .55),
    );

class _ServerSong extends PreviewSong {
  _ServerSong(this.keyId, String title, this.artist, this.credit, this.bars,
      this.timing, {this.provider, this.limit = 30})
      : super(keyId, title, Colors.primaries[keyId % Colors.primaries.length],
            const []);
  final int keyId;
  @override
  final String artist;
  final String credit;
  final String bars;
  @override
  final LyricTimeline? timing;
  final MusicProvider? provider;
  @override
  final int limit;
}

_ServerSong? _serverSong(Map row) {
  final id = row['id'];
  if (id is! int || id < 100 || id > 9999999999) return null;
  final bars = row['waveform'];
  if (bars is! String ||
      (bars.isNotEmpty && !RegExp(r'^[0-9a-f]{100}$').hasMatch(bars))) {
    return null;
  }
  final provider = MusicProvider.named(row['provider']);
  final hosted = provider != null;
  if (!hosted && (row['provider'] != null || id > 99999999 || bars.isEmpty))
    return null;
  final limit = row['limit'];
  if (hosted && (limit is! int || limit < 0 || limit > 30)) return null;
  final lrc = row['lrc'];
  if (hosted && provider != MusicProvider.vk && lrc is String && lrc.isNotEmpty)
    return null;
  LyricTimeline? timeline;
  if (lrc is String && lrc.isNotEmpty) {
    try {
      timeline = LyricTimeline.lrc(lrc, 60000);
    } on FormatException {
      timeline = null;
    }
  }
  if (row['title'] is! String ||
      row['artist'] is! String ||
      row['credit'] is! String) {
    return null;
  }
  return _ServerSong(
      id, row['title'], row['artist'], row['credit'], bars, timeline,
      provider: provider, limit: hosted ? (limit as int) : 30);
}

final _catalogue = FutureProvider<List<PreviewSong>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final res = await api.dio
      .get<List<dynamic>>('/feed/music', queryParameters: {'v': '3'});
  final result = <PreviewSong>[];
  for (final row in res.data?.whereType<Map>() ?? const <Map>[]) {
    final id = row['id'];
    if (id is! int) continue;
    if (id >= 0 &&
        id < PreviewSong.songs.length &&
        (!MusicClip.catalogue || id == 4)) {
      result.add(PreviewSong.songs[id]);
    } else {
      final song = _serverSong(row);
      if (song != null) result.add(song);
    }
  }
  return result;
});

final _remoteSong = FutureProvider.autoDispose
    .family<PreviewSong?, (MusicProvider, int)>((ref, key) async {
  final (provider, id) = key;
  final api = ref.watch(apiClientProvider);
  try {
    final res =
        await api.dio.get<Map<String, dynamic>>('${provider.endpoint}/$id');
    final song = _serverSong(res.data ?? <String, dynamic>{});
    return song != null && song.provider == provider && song.id == id
        ? song
        : null;
  } catch (_) {
    return null;
  }
});

class PreviewSong {
  const PreviewSong(this.id, this.title, this.ink, this.lines);

  final int id;
  final String title;
  final Color ink;
  final List<String> lines;

  String get artist => id == 4
      ? 'Bautsch'
      : id < 2
          ? 'Kyron'
          : 'Kevin MacLeod';
  MusicProvider? get provider => null;
  bool get hosted => provider != null;
  String get identity => hosted ? '${provider!.name}:$id' : id.toString();
  bool matches(String q) => '$title $artist'.toLowerCase().contains(q);
  int get limit => MusicClip.limits[id];
  static const songs = [
    // Spoken lines start every five seconds.
    PreviewSong(0, 'Last bus to Osu', Color(0xff963022), [
      'I left a light on',
      'Above the corner shop',
      'You waved across the road',
      'The last bus didn’t stop',
      'So we walked home',
      'Through the waking town',
      'And when the sun came up',
      'We took the long way round',
      'The long way round',
    ]),
    PreviewSong(1, 'Sea glass', Color(0xff194440), []),
    PreviewSong(2, 'Carefree', Color(0xff885019), []),
    PreviewSong(3, 'Monkeys Spinning Monkeys', Color(0xff51396b), []),
    PreviewSong(4, 'Auld Lang Syne', Color(0xff895d32), []),
  ];

  LyricTimeline? get timing => _timings[id];
  String? lineAt(int seconds) {
    final line = timing?.at(seconds * 1000).text;
    return line == null || line.isEmpty ? null : line;
  }
}

Future<PreviewSong?> chooseMusic(BuildContext context) {
  final bundled = !MusicClip.catalogue &&
      (!MusicClip.enabled || const String.fromEnvironment('shots').isNotEmpty);
  final scope =
      bundled ? null : ProviderScope.containerOf(context, listen: false);
  final user = scope?.read(currentUserProvider).asData?.value.id;
  return Navigator.of(context).push<PreviewSong>(MaterialPageRoute(
    builder: (_) => _MusicPicker(
      load: () =>
          scope?.refresh(_catalogue.future) ?? Future.value(PreviewSong.songs),
      discover: scope == null
          ? null
          : (term, cancel) async {
              var failures = 0;
              final groups =
                  await Future.wait(MusicProvider.values.map((provider) async {
                if (provider == MusicProvider.vk && provider.host.isEmpty)
                  return <_ServerSong>[];
                try {
                  final response = await scope
                      .read(apiClientProvider)
                      .dio
                      .get<List<dynamic>>(provider.endpoint,
                          queryParameters: {'q': term}, cancelToken: cancel);
                  return (response.data ?? [])
                      .whereType<Map>()
                      .map(_serverSong)
                      .whereType<_ServerSong>()
                      .where((s) => s.provider == provider)
                      .toList();
                } on DioException {
                  if (cancel.isCancelled) rethrow;
                  failures++;
                  return <_ServerSong>[];
                }
              }));
              if (failures ==
                  MusicProvider.values.where((p) => p.host.isNotEmpty).length) {
                throw StateError('Online music unavailable');
              }
              return groups.expand((g) => g).toList();
            },
      historyKey: bundled
          ? 'music.demo'
          : user == null
              ? null
              : 'music.recent.$user',
    ),
  ));
}

class _MusicPicker extends StatefulWidget {
  const _MusicPicker(
      {required this.load, required this.historyKey, required this.discover});
  final Future<List<PreviewSong>> Function() load;
  final String? historyKey;
  final Future<List<PreviewSong>> Function(String, CancelToken)? discover;

  @override
  State<_MusicPicker> createState() => _MusicPickerState();
}

class _MusicPickerState extends State<_MusicPicker> {
  final _search = TextEditingController();
  late Future<List<PreviewSong>> _songs = widget.load();
  bool _recent = false;
  List<String> _ids = const [];
  final _found = <String, PreviewSong>{};
  List<PreviewSong> _results = const [];
  CancelToken? _request;
  Timer? _delay;
  String? _term;
  bool _busy = false, _unavailable = false;
  bool _vk = false;
  int _nextSearch = 0;
  List<Map> _matches = const [];
  // VK prepare-request flow: VK ids the user asked to prepare, and the poll
  // timer that watches for readiness without re-searching.
  final Set<int> _preparing = {};
  final Set<int> _prepareFailed = {};
  Timer? _preparePoll;
  int _preparePolls = 0;
  final _vkScroll = ScrollController();
  List<({int page, List<Map> rows})> _vkPages = const [];
  String? _vkListId, _vkNextCursor;
  bool _vkLoadingMore = false, _vkMoreError = false;

  void _tab({bool vk = false, bool recent = false}) {
    if (_vk == vk && _recent == recent) return;
    _delay?.cancel();
    _request?.cancel();
    _preparePoll?.cancel();
    _preparePoll = null;
    setState(() {
      _vk = vk;
      _recent = recent;
      _term = null;
      _busy = false;
      _unavailable = false;
    });
    if (recent) {
      unawaited(_restoreRecent());
    } else {
      _lookup();
    }
  }

  void _lookup() {
    if (_vk) {
      _discoverVk();
      return;
    }
    final load = widget.discover;
    final term = _search.text.trim().toLowerCase();
    if (_recent || load == null || term == _term) return;
    _term = term;
    _delay?.cancel();
    _request?.cancel();
    final token = CancelToken();
    _request = token;
    setState(() {
      _busy = term.isEmpty || term.length >= 2;
      _unavailable = false;
      _results = const [];
    });
    if (!_busy) return;
    _delay = Timer(Duration(milliseconds: term.isEmpty ? 0 : 400), () async {
      try {
        final rows = await load(term, token);
        if (!mounted || token.isCancelled) return;
        setState(() {
          _results = rows;
          for (final song in rows) {
            if (_ids.contains(song.identity)) _found[song.identity] = song;
          }
          _busy = false;
        });
      } catch (_) {
        if (mounted && !token.isCancelled)
          setState(() {
            _busy = false;
            _unavailable = true;
          });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _search.addListener(_lookup);
    _vkScroll.addListener(_maybeLoadMoreVk);
    _lookup();
    unawaited(_history());
  }

  void _discoverVk() {
    final term = _search.text.trim();
    if (_term == term) return;
    if (_vkScroll.hasClients) _vkScroll.jumpTo(0);
    _term = term;
    _delay?.cancel();
    _request?.cancel();
    final token = CancelToken();
    _request = token;
    setState(() {
      _matches = const [];
      _vkPages = const [];
      _vkListId = null;
      _vkNextCursor = null;
      _vkLoadingMore = false;
      _vkMoreError = false;
      _unavailable = false;
      _busy = term.length >= 2 && term.length <= 80;
    });
    if (!_busy) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final wait = math.max(650, _nextSearch - now);
    _delay = Timer(Duration(milliseconds: wait), () async {
      if (!mounted || token.isCancelled) return;
      _nextSearch = DateTime.now().millisecondsSinceEpoch + 3300;
      try {
        await _fetchVkPage(term, token, append: false);
      } catch (_) {
        if (!mounted || token.isCancelled) return;
        setState(() {
          _busy = false;
          _unavailable = true;
        });
      }
    });
  }

  Future<void> _fetchVkPage(String term, CancelToken token,
      {required bool append, String? cursor}) async {
    try {
      final dio = ProviderScope.containerOf(context, listen: false)
          .read(apiClientProvider)
          .dio;
      final response = await dio.post<Map<String, dynamic>>(
        '/feed/music/vk/discover',
        data: {
          'term': term,
          'paged': true,
          if (cursor != null) 'cursor': cursor,
        },
        cancelToken: token,
      );
      if (!mounted || token.isCancelled) return;
      final data = response.data ?? const <String, dynamic>{};
      final rows = (data['items'] is List ? data['items'] as List : const [])
          .whereType<Map>()
          .where((row) => row['title'] is String && row['artist'] is String)
          .toList();
      final page = data['page'] is int
          ? data['page'] as int
          : (append ? _vkPages.length + 1 : 1);
      final listId = data['listId'] is String ? data['listId'] as String : null;
      setState(() {
        if (!append) {
          _vkPages = [(page: page, rows: rows)];
          _vkListId = listId;
        } else if (listId == _vkListId) {
          _vkPages = [..._vkPages, (page: page, rows: rows)];
        } else {
          _vkLoadingMore = false;
          _vkMoreError = true;
          return;
        }
        _matches = [for (final group in _vkPages) ...group.rows];
        _vkNextCursor =
            data['nextCursor'] is String ? data['nextCursor'] as String : null;
        _vkLoadingMore = false;
        _vkMoreError = false;
        _busy = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_vk || _vkNextCursor == null) return;
        if (_matches.isEmpty) {
          Timer(const Duration(milliseconds: 600),
              () => unawaited(_loadNextVkPage()));
        } else if (_vkScroll.hasClients) {
          _maybeLoadMoreVk();
        }
      });
    } catch (error) {
      if (!mounted || token.isCancelled) return;
      if (append &&
          error is DioException &&
          error.response?.statusCode == 400) {
        _term = null;
        _vkNextCursor = null;
        _discoverVk();
        return;
      }
      setState(() {
        _busy = false;
        _vkLoadingMore = false;
        if (append) {
          _vkMoreError = true;
        } else {
          _unavailable = true;
        }
      });
    }
  }

  void _maybeLoadMoreVk() {
    if (!_vkScroll.hasClients) return;
    final position = _vkScroll.position;
    if (position.maxScrollExtent - position.pixels < 320) {
      unawaited(_loadNextVkPage());
    }
  }

  Future<void> _loadNextVkPage() async {
    final cursor = _vkNextCursor;
    final term = _term;
    if (!mounted ||
        !_vk ||
        term == null ||
        cursor == null ||
        _vkLoadingMore ||
        _vkMoreError) return;
    final token = CancelToken();
    _request?.cancel();
    _request = token;
    setState(() => _vkLoadingMore = true);
    await _fetchVkPage(term, token, append: true, cursor: cursor);
  }

  // Ask the API to prepare one search-only VK hit (prioritized queue), then
  // poll readiness. Playback still requires the verified signed delivery.
  Future<void> _refreshVkReady(Iterable<int> ids) async {
    // Resolve each selected ID directly; the original search phrase may not be
    // a literal substring of the returned title/artist. Keep its page position.
    final dio = ProviderScope.containerOf(context, listen: false)
        .read(apiClientProvider)
        .dio;
    final readyById = <int, Map>{};
    for (final id in ids) {
      try {
        final res = await dio.get<Map<String, dynamic>>(
          '${MusicProvider.vk.endpoint}/$id',
        );
        final row = res.data;
        final song = row == null ? null : _serverSong(row);
        if (song != null &&
            song.provider == MusicProvider.vk &&
            song.id == id) {
          readyById[id] = row!;
        }
      } catch (_) {
        // Keep the search-only row if the signed ready record is not available.
      }
    }
    if (!mounted) return;
    setState(() {
      _preparing.removeAll(ids);
      _prepareFailed.addAll(ids.where((id) => !readyById.containsKey(id)));
      _prepareFailed.removeAll(readyById.keys);
      _vkPages = [
        for (final page in _vkPages)
          (
            page: page.page,
            rows: [
              for (final row in page.rows)
                if (row['id'] is int && readyById.containsKey(row['id']))
                  readyById[row['id']]!
                else
                  row,
            ],
          ),
      ];
      _matches = [for (final page in _vkPages) ...page.rows];
    });
  }

  Future<void> _prepareVk(int id) async {
    if (_preparing.contains(id)) return;
    setState(() {
      _preparing.add(id);
      _prepareFailed.remove(id);
    });
    try {
      final scope = ProviderScope.containerOf(context, listen: false);
      final dio = scope.read(apiClientProvider).dio;
      final res = await dio.post<Map<String, dynamic>>(
        '/feed/music/vk/prepare',
        data: {'id': '$id'},
      );
      final state = res.data?['state'];
      if (!mounted) return;
      if (state == 'ready') {
        await _refreshVkReady({id});
      } else if (state == 'pending') {
        _schedulePreparePoll();
      } else {
        _preparing.remove(id);
        _prepareFailed.add(id);
        setState(() {});
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _preparing.remove(id);
        _prepareFailed.add(id);
      });
    }
  }

  void _schedulePreparePoll() {
    _preparePoll?.cancel();
    if (_preparing.isEmpty) return;
    _preparePolls = 0;
    _preparePoll = Timer.periodic(const Duration(seconds: 4), (_) {
      unawaited(_pollPrepare());
    });
  }

  bool _pollingVk = false;

  Future<void> _pollPrepare() async {
    if (_pollingVk) return;
    _pollingVk = true;
    try {
      await _checkVkRows();
    } finally {
      _pollingVk = false;
    }
  }

  Future<void> _checkVkRows() async {
    if (!mounted || _preparing.isEmpty) {
      _preparePoll?.cancel();
      _preparePoll = null;
      return;
    }
    // Bound polling (~2 minutes). The user can tap again to resume.
    if (++_preparePolls > 30) {
      _preparePoll?.cancel();
      _preparePoll = null;
      setState(() {
        _prepareFailed.addAll(_preparing);
        _preparing.clear();
      });
      return;
    }
    try {
      final scope = ProviderScope.containerOf(context, listen: false);
      final dio = scope.read(apiClientProvider).dio;
      final ids = _preparing.toList();
      final readyIds = <int>{};
      for (final id in ids) {
        final res = await dio.post<Map<String, dynamic>>(
          '/feed/music/vk/prepare',
          data: {'id': '$id'},
        );
        if (res.data?['state'] == 'ready') {
          readyIds.add(id);
        }
      }
      if (!mounted) return;
      if (readyIds.isNotEmpty) {
        await _refreshVkReady(readyIds);
        if (!mounted) return;
      }
      if (_preparing.isEmpty) {
        _preparePoll?.cancel();
        _preparePoll = null;
      }
      setState(() {});
    } catch (_) {
      // Transient network failure: keep polling until the bound.
    }
  }

  Widget _vkResults() {
    if (_busy) return const Center(child: CircularProgressIndicator());
    if (_unavailable) {
      return Center(
        child: TextButton(
          onPressed: () {
            _term = null;
            _discoverVk();
          },
          child: const Text('VK search failed · Retry'),
        ),
      );
    }
    final length = _search.text.trim().length;
    if (length < 2 || length > 80) {
      return const Center(child: Text('Enter 2–80 characters to search VK'));
    }
    if (_matches.isEmpty && _vkNextCursor != null) {
      if (_vkMoreError) {
        return Center(
          child: TextButton(
            onPressed: () {
              setState(() => _vkMoreError = false);
              unawaited(_loadNextVkPage());
            },
            child: const Text('Could not load more VK results · Retry'),
          ),
        );
      }
      return Center(
        child: _vkLoadingMore
            ? const CircularProgressIndicator()
            : const Text('Looking through the next VK list…'),
      );
    }
    if (_matches.isEmpty) {
      return const Center(child: Text('No VK songs found'));
    }
    final entries = <({int? page, Map<dynamic, dynamic>? row})>[];
    for (final page in _vkPages) {
      entries.add((page: page.page, row: null));
      for (final row in page.rows) {
        entries.add((page: null, row: row));
      }
    }
    final showFooter = _vkMoreError || _vkLoadingMore;
    return ListView.builder(
      controller: _vkScroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: entries.length + (showFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == entries.length) {
          if (_vkMoreError) {
            return TextButton(
              onPressed: () {
                setState(() => _vkMoreError = false);
                unawaited(_loadNextVkPage());
              },
              child: const Text('Could not load more VK results · Retry'),
            );
          }
          return const Padding(
            padding: EdgeInsets.all(SpacingTokens.space16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final entry = entries[index];
        if (entry.page != null) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(
                SpacingTokens.space16,
                SpacingTokens.space16,
                SpacingTokens.space16,
                SpacingTokens.space8),
            child: Text('VK list · page ${entry.page}',
                style: Theme.of(context).textTheme.labelMedium),
          );
        }
        final row = entry.row!;
        final song = _serverSong(row);
        final id = row['id'] is int ? row['id'] as int : null;
        final preparing = id != null && _preparing.contains(id);
        final failed = id != null && _prepareFailed.contains(id);
        final title = row['title'] as String;
        final artist = row['artist'] as String;
        final coverId = id ?? 100 + title.hashCode.abs() % 999999;
        final cover = song ??
            _ServerSong(coverId, title, artist, '', '', null,
                provider: MusicProvider.vk);
        final ready = song != null && song.provider == MusicProvider.vk;
        return ListTile(
          leading: _Sleeve(cover, 44),
          title: Text(title,
              style: _titleStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(ready ? '$artist · Playable' : artist,
              style: _artistStyle(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          trailing: ready
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  if (song.timing != null)
                    Text('LYRICS',
                        style: Theme.of(context).textTheme.labelSmall),
                  VinylPreview(
                    clip: MusicClip(song.id, provider: song.provider),
                    resolved: song,
                    listenOnly: true,
                  ),
                ])
              : Text(
                  preparing
                      ? 'Preparing…'
                      : failed
                          ? 'Failed · Retry'
                          : row['pending'] == true
                              ? 'Pending · Tap to prepare'
                              : 'Unavailable',
                  maxLines: 2,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
          onTap: ready
              ? () {
                  unawaited(_history(song.identity));
                  Navigator.pop(context, song);
                }
              : id == null || preparing
                  ? null
                  : () => unawaited(_prepareVk(id)),
        );
      },
    );
  }

  Future<void> _history([String? selection]) async {
    final key = widget.historyKey;
    if (key == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList(key) ?? [];
      if (selection != null) {
        final updated = {selection, ...ids};
        await prefs.setStringList(key, updated.take(30).toList());
      } else if (mounted) {
        setState(() => _ids = ids);
        await _restoreRecent();
      }
    } catch (_) {
      // History is optional. A storage failure must never block attaching music.
    }
  }

  bool _restoring = false;
  Future<void> _restoreRecent() async {
    if (_restoring || !_recent || widget.discover == null) return;
    _restoring = true;
    try {
      for (final key in _ids.take(30)) {
        if (!mounted || !_recent) return;
        final parts = key.split(':');
        if (parts.length != 2 || _found.containsKey(key)) continue;
        final provider = MusicProvider.named(parts.first);
        final id = int.tryParse(parts.last);
        if (provider == null || id == null) continue;
        final result = await ProviderScope.containerOf(context, listen: false)
            .read(_remoteSong((provider, id)).future);
        if (mounted && result != null) setState(() => _found[key] = result);
      }
    } finally {
      _restoring = false;
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _request?.cancel();
    _preparePoll?.cancel();
    _vkScroll.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const KyronAppBar(title: Text('Add music')),
        body: SafeArea(
            top: false,
            child: Column(children: [
              Padding(
                  padding: const EdgeInsets.all(SpacingTokens.space16),
                  child: ListSearchField(
                      controller: _search, hint: 'Search songs or artists')),
              const Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: SpacingTokens.space16),
                  child: BrokenRuleLine()),
              const SizedBox(height: SpacingTokens.space8),
              ListChipRow(children: [
                ListChip(
                    label: 'All songs',
                    selected: !_recent && !_vk,
                    onTap: () => _tab()),
                const SizedBox(width: SpacingTokens.space8),
                if (MusicClip.preview && MusicProvider.vk.host.isNotEmpty) ...[
                  ListChip(
                    label: 'VK Music',
                    selected: _vk,
                    onTap: () => _tab(vk: true),
                  ),
                  const SizedBox(width: SpacingTokens.space8),
                ],
                ListChip(
                    label: 'Recently used',
                    selected: _recent,
                    onTap: () => _tab(recent: true)),
              ]),
              const SizedBox(height: SpacingTokens.space8),
              const RuleLine(),
              if (_vk)
                const Padding(
                  padding: EdgeInsets.all(SpacingTokens.space8),
                  child: Text('VK searches go to @vkmusic_bot on Telegram'),
                ),
              Expanded(
                  child: FutureBuilder<List<PreviewSong>>(
                      future: _songs,
                      builder: (context, snapshot) {
                        if (_vk) return _vkResults();
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final songs = snapshot.data ??
                            (MusicClip.catalogue
                                ? const <PreviewSong>[]
                                : PreviewSong.songs);
                        final byId = {
                          ..._found,
                          for (final song in songs) song.identity: song
                        };
                        final source = _recent
                            ? _ids
                                .map((id) => byId[id])
                                .whereType<PreviewSong>()
                            : [...songs, ..._results];
                        return Column(children: [
                          if (snapshot.hasError)
                            TextButton(
                                onPressed: () =>
                                    setState(() => _songs = widget.load()),
                                child: Text(MusicClip.catalogue
                                    ? 'Music unavailable · Retry'
                                    : 'Showing downloaded songs · Retry')),
                          if (_unavailable && !_recent)
                            TextButton(
                                onPressed: () {
                                  _term = null;
                                  _lookup();
                                },
                                child: const Text(
                                    'Online music unavailable · Retry')),
                          if (songs.isNotEmpty ||
                              !snapshot.hasError ||
                              _results.isNotEmpty ||
                              _found.isNotEmpty)
                            Expanded(
                                child: ValueListenableBuilder<TextEditingValue>(
                                    valueListenable: _search,
                                    builder: (context, value, _) {
                                      final q = value.text.trim().toLowerCase();
                                      final matches = source
                                          .where((song) =>
                                              song.matches(q) ||
                                              (!_recent && song.hosted))
                                          .toList();
                                      if (matches.isEmpty && _busy && !_recent)
                                        return const Center(
                                            child: CircularProgressIndicator());
                                      if (matches.isEmpty)
                                        return Center(
                                            child: Text(_recent && q.isEmpty
                                                ? 'Songs you select will appear here'
                                                : 'No songs found'));
                                      return ListView.builder(
                                          key: ValueKey(_recent),
                                          keyboardDismissBehavior:
                                              ScrollViewKeyboardDismissBehavior
                                                  .onDrag,
                                          itemCount: matches.length,
                                          itemBuilder: (context, index) {
                                            final song = matches[index];
                                            return ListTile(
                                              key: ValueKey(song.identity),
                                              leading: _Sleeve(song, 44),
                                              title: Text(song.title,
                                                  style: _titleStyle,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis),
                                              subtitle: Text(song.artist,
                                                  style: _artistStyle(context),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis),
                                              trailing: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    if (song.timing != null)
                                                      Text('LYRICS',
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .labelSmall),
                                                    VinylPreview(
                                                        clip: MusicClip(song.id,
                                                            provider:
                                                                song.provider),
                                                        resolved: song,
                                                        listenOnly: true),
                                                  ]),
                                              onTap: () {
                                                unawaited(
                                                    _history(song.identity));
                                                Navigator.pop(context, song);
                                              },
                                            );
                                          });
                                    })),
                        ]);
                      })),
            ])),
      );
}

class _Sleeve extends StatelessWidget {
  const _Sleeve(this.song, this.size);
  final PreviewSong song;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _Artwork(song)),
      );
}

// Share rasterized grain and grooves across posts. Bound memory independently
// of the length of the feed and dispose evicted GPU resources.
final _textures = <String, ui.Image>{};
// Bound retained RGBA pixels across feed cards and display sizes.
const _textureBudget = 4 * 1024 * 1024;
int _textureBytes = 0;

void _cached(
    Canvas canvas, Size size, String key, void Function(Canvas, Size) draw) {
  final id = '$key-${size.width.round()}';
  var image = _textures.remove(id);
  if (image == null) {
    final pixels = (size.width * 3).ceil().clamp(1, 480).toInt();
    final recorder = ui.PictureRecorder();
    final surface = Canvas(recorder)..scale(pixels / size.width);
    draw(surface, size);
    final picture = recorder.endRecording();
    final bytes = pixels * pixels * 4;
    while (_textures.length >= 16 || _textureBytes + bytes > _textureBudget) {
      final oldest = _textures.remove(_textures.keys.first)!;
      _textureBytes -= oldest.width * oldest.height * 4;
      oldest.dispose();
    }
    image = picture.toImageSync(pixels, pixels);
    picture.dispose();
    _textureBytes += bytes;
  }
  _textures[id] = image;
  canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low);
}

class _Artwork extends CustomPainter {
  const _Artwork(this.song);
  final PreviewSong song;

  @override
  void paint(Canvas c, Size size) =>
      _cached(c, size, "cover-${song.identity}", _draw);
  void _draw(Canvas c, Size size) {
    final s = size.width;
    final paper = Path.combine(
        PathOperation.difference,
        Path()
          ..addRRect(RRect.fromRectAndRadius(
              Offset.zero & size, Radius.circular(s * .058))),
        Path()
          ..addOval(
              Rect.fromCircle(center: Offset(s, s / 2), radius: s * .045)));

    c.save();
    c.clipPath(paper);
    c.scale(s / 180);
    final p = Paint();
    final stock = song.id == 0 ? 0xff272525 : 0xff183536;
    c.drawColor(Color(stock), BlendMode.srcOver);
    final random = math.Random(song.id);
    for (final color in [0x26ffffff, 0x55000000]) {
      p.color = Color(color);
      p.strokeWidth = .65;
      for (var i = 0; i < 2200; i++) {
        final at = Offset(random.nextDouble() * 180, random.nextDouble() * 180);
        c.drawLine(at, at + const Offset(.6, 0), p);
      }
    }
    // Fold and paper seam along the spine.
    p.color = Colors.black38;
    c.drawLine(const Offset(5, 0), const Offset(5, 180), p);
    p.color = Colors.white12;
    c.drawLine(const Offset(6, 0), const Offset(6, 180), p);
    c.drawLine(const Offset(0, 2), const Offset(180, 2), p);
    const foil = Color(0xffe0d1b9);
    final title = TextPainter(
      text: TextSpan(
        text: song is _ServerSong
            ? song.title
            : const [
                'Last bus\nto Osu',
                'Sea\nglass',
                'Carefree',
                'Monkeys\nSpinning\nMonkeys',
                'Auld Lang\nSyne'
              ][song.id],
        style: const TextStyle(
          color: foil,
          fontFamily: 'Newsreader',
          fontWeight: FontWeight.w500,
          height: .98,
        ),
      ),
      maxLines: 3,
      ellipsis: "…",
      textScaler: TextScaler.linear(song.id < 2
          ? 2.5
          : song.id >= 100
              ? 1.55
              : 2),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 160);
    title.paint(c, const Offset(16, 24));
    title.dispose();
    p.color = foil;
    c.drawLine(const Offset(16, 145), const Offset(164, 145), p);
    final imprint = TextPainter(
      text: const TextSpan(
        text: 'KYRON     /     STEREO          33 RPM',
        style: TextStyle(
          color: foil,
          fontFamily: 'Inter',
          letterSpacing: .8,
        ),
      ),
      textScaler: const TextScaler.linear(.5),
      textDirection: TextDirection.ltr,
    )..layout();
    imprint.paint(c, const Offset(16, 153));
    imprint.dispose();
    c.restore();
    c.drawPath(
      paper,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .6
        ..color = Colors.white24,
    );
  }

  @override
  bool shouldRepaint(_Artwork old) => old.song != song;
}

class VinylPreview extends StatefulWidget {
  const VinylPreview({
    super.key,
    required this.clip,
    this.onChanged,
    this.listenOnly = false,
    this.autoplay = false,
    this.resolved,
  });
  final bool autoplay;
  final bool listenOnly;
  final MusicClip clip;
  final PreviewSong? resolved;
  PreviewSong get song =>
      resolved ?? PreviewSong.songs[clip.remote ? 0 : clip.track];
  final ValueChanged<MusicClip?>? onChanged;

  @override
  State<VinylPreview> createState() => _VinylPreviewState();
}

class _VinylPreviewState extends State<VinylPreview>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);
  final _slide = ValueNotifier<int>(0);
  Duration _last = Duration.zero;
  double _extension = 0;
  bool _loading = false;
  bool _opening = false;
  double _start = 0;
  double _travel = 0;
  double _speed = 0;
  double _rotation = 0;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    final scroll = widget.autoplay
        ? Scrollable.maybeOf(context)?.position.isScrollingNotifier
        : null;
    if (_scroll != scroll) {
      _scroll?.removeListener(_schedule);
      _scroll = scroll?..addListener(_schedule);
    }
    _syncMotion();
  }

  void _syncMotion() {
    if (widget.listenOnly) return;
    final open = playing || _loading;
    if (_opening != open) {
      _opening = open;
      _start = _extension;
      _travel = 0;
    }
    if (_still) {
      _ticker.stop();
      _extension = _start = open ? 1 : 0;
      _travel = 1;
      _speed = 0;
    } else if (!_ticker.isActive && (open || _extension > 0 || _speed > 0)) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1000000;
    _last = elapsed;
    final previous = _extension;
    if (angle == null) {
      _travel += dt;
      if (!_opening) {
        final t = (_travel / .26).clamp(0.0, 1.0).toDouble();
        _extension = _start * (1 - Curves.easeInOut.transform(t));
      } else if (_travel < .20) {
        final t = Curves.easeOutQuad.transform(_travel / .20);
        _extension = _start + (1 - _start) * t;
      } else if (_travel < .38) {
        // One inward recoil of roughly eight logical pixels, then settle.
        final phase = (_travel - .20) / .18;
        _extension = 1.0 - .14 * math.pow(math.sin(math.pi * phase), 2);
      } else {
        _extension = 1;
      }
      final target = playing ? 1.0 : 0.0;
      _speed += (target - _speed).clamp(-dt * 5, dt * 6);
      _rotation = (_rotation + dt * _speed * 2 * math.pi / 1.8) % (2 * math.pi);
    }
    if (previous != _extension) _slide.value++;
    if (angle == null && _speed != 0) _frame.value++;
    if (!_opening && _extension == 0 && _speed == 0) _ticker.stop();
  }

  static _VinylPreviewState? owner;
  Timer? timer;
  final _position = ValueNotifier<int>(0);
  int get position => _position.value;
  set position(int value) {
    _position.value = value;
  }

  Timer? _settle;
  double _visible = 0;
  bool _manual = false, _blocked = false, _allowed = false;
  ValueNotifier<bool>? _scroll;
  bool get _eligible =>
      widget.autoplay &&
      _allowed &&
      !_blocked &&
      !_manual &&
      _visible >= .70 &&
      MusicClip.enabled;

  void _withdraw() {
    _settle?.cancel();
    VideoStage.instance.withdraw(this);
  }

  void _stage(bool active) {
    if (!mounted) return;
    if (!active) {
      if (owner == this) setState(stop);
      _manual = false;
    } else if (_eligible && owner != this && _scroll?.value != true) {
      toggle();
    }
  }

  void _schedule() {
    _settle?.cancel();
    if (!mounted || _manual) return;
    if (_blocked && owner == this && !playing && ready) return;
    if (!_eligible) {
      _withdraw();
      if (owner == this) setState(stop);
      return;
    }
    if (_scroll?.value == true) return;
    _settle = Timer(const Duration(milliseconds: 280), () {
      if (!mounted ||
          !_eligible ||
          _scroll?.value == true ||
          ModalRoute.of(context)?.isCurrent == false) return;
      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;
      final y = box.localToGlobal(box.size.center(Offset.zero)).dy;
      final stage = VideoStage.instance;
      stage.report(this,
          visibleFraction: _visible,
          distance: (y - MediaQuery.sizeOf(context).height / 2).abs(),
          onChanged: _stage);
      if (stage.active == this && owner != this) _stage(true);
    });
  }

  void _visibility(VisibilityInfo info) {
    if (!mounted) return;
    _visible = info.visibleFraction;
    if (_visible == 0) {
      _manual = false;
      _withdraw();
      if (owner == this) setState(stop);
    } else if (widget.autoplay) {
      _schedule();
    }
  }

  void _tap() {
    unawaited(HapticFeedback.mediumImpact());
    final pause = owner == this && (playing || _loading);
    _manual = !pause;
    _blocked = true;
    _withdraw();
    if (!pause) VideoStage.instance.claim(this, _stage);
    toggle();
  }

  int get offset => widget.clip.offset;
  bool get lyrics => widget.clip.lyrics;
  bool playing = false;
  bool ready = false;
  bool failed = false;
  double? angle;
  bool polling = false;
  final visibilityKey = UniqueKey();

  void send(String action, [int value = 0]) {
    if (owner == this) unawaited(_audio.invokeMethod<void>(action, value));
  }

  CancelToken? _download;
  Future<void> _fetchPcm() async {
    final cancel = CancelToken();
    _download = cancel;
    try {
      final api = ProviderScope.containerOf(context, listen: false)
          .read(apiClientProvider);
      if (widget.clip.provider != null) {
        final id = widget.clip.track;
        final res = await api.dio.get<Map<String, dynamic>>(
            '${widget.clip.provider!.endpoint}/$id',
            cancelToken: cancel);
        final row = res.data ?? <String, dynamic>{};
        final track = _serverSong(row);
        final delivery = MusicDelivery.parse(row);
        if (track == null ||
            track.provider != widget.clip.provider ||
            track.id != id ||
            track.limit < offset ||
            delivery == null) throw const FormatException();
        final bytes = await delivery.fetch(cancel);
        if (!mounted || owner != this || cancel.isCancelled) return;
        await _audio.invokeMethod<void>('encoded', bytes);
        if (mounted && owner == this && !cancel.isCancelled) _watch();
        return;
      }
      final response = await api.dio.get<List<int>>(
          '/feed/music/${widget.song.id}/audio',
          options: Options(
              responseType: ResponseType.bytes,
              receiveTimeout: const Duration(seconds: 25)),
          cancelToken: cancel);
      if (!mounted || owner != this || cancel.isCancelled) return;
      final data = response.data;
      if (data == null || data.length != 2880000) throw const FormatException();
      await _audio.invokeMethod<void>(
          'remote', data is Uint8List ? data : Uint8List.fromList(data));
      if (mounted && owner == this && !cancel.isCancelled) _watch();
    } catch (_) {
      if (!mounted || owner != this || cancel.isCancelled) return;
      _withdraw();
      setState(() {
        stop();
        failed = true;
      });
    }
  }

  void stop() {
    _download?.cancel();
    _download = null;
    timer?.cancel();
    send('close');
    if (owner == this) owner = null;
    ready = playing = failed = false;
    position = 0;
    angle = null;
    _seeking = false;
    _loading = _opening = false;
    _extension = _speed = _rotation = 0;
    if (!widget.listenOnly) _ticker.stop();
  }

  void _watch() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 33), (_) => poll());
  }

  void toggle() {
    if (owner == this && _loading) {
      setState(stop);
      return;
    }
    if (owner == this && ready) {
      setState(() {
        playing = !playing;
        _syncMotion();
      });
      send('play', playing ? 1 : 0);
      if (playing) {
        _watch();
      } else {
        timer?.cancel();
        timer = null;
      }
      return;
    }
    final old = owner;
    if (old != null && old.mounted) {
      old._withdraw();
      old._manual = false;
      old.setState(old.stop);
    }
    owner = this;
    _loading = true;
    _syncMotion();
    if (widget.clip.remote) {
      unawaited(_fetchPcm());
    } else {
      send('load', widget.song.id);
      _watch();
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(VinylPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.song != widget.song) {
      _withdraw();
      _blocked = _manual = false;
      stop();
      if (widget.autoplay) _schedule();
    } else if (offset != oldWidget.clip.offset && owner == this && ready) {
      position = 0;
      send('offset', offset);
      if (playing) send('play', 1);
    }
  }

  void change(int seconds, bool show) {
    widget.onChanged?.call(MusicClip(widget.song.id,
        offset: seconds, lyrics: show, provider: widget.song.provider));
  }

  Future<void> poll() async {
    if (polling || angle != null || _seeking || failed) return;
    final requested = widget.song;
    final requestedOffset = offset;
    final session = timer;
    polling = true;
    try {
      final state = await _audio.invokeListMethod<Object>('state');
      if (!mounted ||
          owner != this ||
          requested != widget.song ||
          requestedOffset != offset ||
          session != timer ||
          _seeking ||
          state == null ||
          angle != null) return;
      if (!ready && state[2] == true) {
        _loading = false;
        ready = playing = true;
        send('offset', offset);
        if (position > 0) send('jump', position);
        send('play', 1);
        setState(() {});
        return;
      }
      if (position == state[0] &&
          playing == state[1] &&
          ready == state[2] &&
          failed == state[3]) return;
      position = state[0] as int;
      if (playing == state[1] && ready == state[2] && failed == state[3])
        return;
      if (state[3] == true || (playing && state[1] == false)) {
        _blocked = true;
        _manual = false;
        _withdraw();
      }
      setState(() {
        playing = state[1] as bool;
        ready = state[2] as bool;
        failed = state[3] as bool;
        if (failed) _loading = false;
        if (failed || (ready && !playing)) timer?.cancel();
        _syncMotion();
      });
    } finally {
      polling = false;
    }
  }

  Duration? _stamp;
  bool _seeking = false;
  void _scratch(Offset local, double size, Duration? time) {
    if (angle == null || owner != this) return;
    final vector = local - Offset(size / 2, size / 2);
    if (vector.distance < 6) {
      _stamp = null;
      return;
    }
    final next = vector.direction;
    final previous = _stamp;
    _stamp = time;
    final delta = (next - angle! + math.pi) % (2 * math.pi) - math.pi;
    angle = next;
    if (previous == null || time == null) return;
    final dt = ((time - previous).inMicroseconds / 1e6).clamp(.004, .10);
    final turns = delta / (2 * math.pi);
    _rotation += delta;
    _frame.value++;
    position =
        (position + turns * 1.8 * _rate).round().clamp(0, _length - 1).toInt();
    unawaited(_audio.invokeMethod<void>(
        'scratch', [position, (turns * 1800 / dt).round()]));
  }

  void release() {
    if (angle == null) return;
    _stamp = null;
    angle = null;
    send('release');
    if (owner == this && !playing) unawaited(poll());
  }

  @override
  void dispose() {
    _scroll?.removeListener(_schedule);
    _withdraw();
    stop();
    _position.dispose();
    if (!widget.listenOnly) _ticker.dispose();
    _slide.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clip.remote && widget.resolved == null) {
      return Consumer(builder: (context, ref, _) {
        Widget preview(PreviewSong resolved) => VinylPreview(
            key: ValueKey(resolved.identity),
            clip: widget.clip,
            autoplay: widget.autoplay,
            listenOnly: widget.listenOnly,
            onChanged: widget.onChanged,
            resolved: resolved);
        if (widget.clip.provider != null) {
          final result = ref
              .watch(_remoteSong((widget.clip.provider!, widget.clip.track)));
          final song = result.asData?.value;
          if (song != null && offset <= song.limit) return preview(song);
          if (result.isLoading) return const SizedBox(height: 48);
        } else {
          final catalog = ref.watch(_catalogue);
          final song = catalog.asData?.value
              .where((s) => s.id == widget.clip.track)
              .firstOrNull;
          if (song != null) return preview(song);
          if (catalog.isLoading) return const SizedBox(height: 48);
        }
        return TextButton(
            onPressed: () {
              if (widget.clip.provider != null) {
                ref.invalidate(
                    _remoteSong((widget.clip.provider!, widget.clip.track)));
              } else {
                ref.invalidate(_catalogue);
              }
            },
            child: const Text('Music unavailable · Retry'));
      });
    }
    final song = widget.song;
    if (widget.listenOnly) {
      return IconButton(
        tooltip: failed
            ? 'Retry preview'
            : _loading
                ? 'Cancel loading'
                : playing
                    ? 'Pause'
                    : 'Preview',
        onPressed: MusicClip.enabled ? _tap : null,
        icon: Stack(alignment: Alignment.center, children: [
          if (_loading || ready)
            SizedBox.square(
                dimension: 34,
                child: ValueListenableBuilder<int>(
                  valueListenable: _position,
                  builder: (context, samples, _) => CircularProgressIndicator(
                    value: _loading
                        ? null
                        : (samples / _length).clamp(0.0, 1.0).toDouble(),
                    strokeWidth: 2.5,
                    strokeCap: StrokeCap.round,
                    color: Theme.of(context).colorScheme.primary,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: .12),
                    semanticsLabel:
                        _loading ? 'Loading preview' : 'Preview progress',
                  ),
                )),
          Icon(
              failed
                  ? Iconsax.info_circle_copy
                  : _loading
                      ? Iconsax.close_circle_copy
                      : playing
                          ? Iconsax.pause
                          : Iconsax.play,
              size: 20),
        ]),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final attachment = VisibilityDetector(
        key: visibilityKey,
        onVisibilityChanged: _visibility,
        child: RepaintBoundary(
            child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    LayoutBuilder(builder: (context, constraints) {
                      final size = math.min(
                          108.0,
                          math.max(constraints.maxWidth * .312,
                              (constraints.maxWidth - 128) / 1.56));
                      final enabled = ready && playing;
                      final disc = GestureDetector(
                        key: const ValueKey('music-disc'),
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragStart: enabled
                            ? (d) {
                                angle = (d.localPosition -
                                        Offset(size / 2, size / 2))
                                    .direction;
                                _stamp = d.sourceTimeStamp;
                                _speed = 0;
                                unawaited(_audio.invokeMethod<void>(
                                    'scratch', [position, 0]));
                              }
                            : null,
                        onHorizontalDragUpdate: enabled
                            ? (d) => _scratch(
                                d.localPosition, size, d.sourceTimeStamp)
                            : null,
                        onHorizontalDragEnd: enabled ? (_) => release() : null,
                        onHorizontalDragCancel: enabled ? release : null,
                        child: AnimatedBuilder(
                          animation: _frame,
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: const _Pressing(),
                              foregroundPainter: _Record(song.ink),
                              size: Size.square(size),
                            ),
                          ),
                          builder: (context, disc) => Transform.rotate(
                            angle: _rotation,
                            child: disc,
                          ),
                        ),
                      );
                      final sleeve = SizedBox(
                        width: size * 1.56,
                        height: size,
                        child: Stack(clipBehavior: Clip.none, children: [
                          AnimatedBuilder(
                            animation: _slide,
                            child: disc,
                            builder: (context, child) {
                              final amount = _extension;
                              return Transform.translate(
                                key: const ValueKey('vinyl-travel'),
                                offset: Offset(size * (.07 + .49 * amount), 0),
                                child: child,
                              );
                            },
                          ),
                          GestureDetector(
                              key: const ValueKey('music-cover'),
                              onTap: MusicClip.enabled ? _tap : null,
                              child:
                                  RepaintBoundary(child: _Sleeve(song, size))),
                        ]),
                      );

                      return Row(children: [
                        sleeve,
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                              Text(song.title,
                                  style: _titleStyle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text(failed ? 'Audio unavailable' : song.artist,
                                  style: _artistStyle(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              if (lyrics && song.timing != null) ...[
                                const SizedBox(height: 14),
                                SizedBox(
                                    height: MediaQuery.textScalerOf(context)
                                            .scale(TypographyTokens.fontSize2) *
                                        2.6,
                                    child: _Words(
                                        song: song,
                                        position: _position,
                                        offset: offset,
                                        still: _still)),
                              ]
                            ]))
                      ]);
                    }),
                    const SizedBox(height: 4),
                    Row(children: [
                      IconButton(
                          enableFeedback: false,
                          tooltip: playing ? 'Pause' : 'Play',
                          onPressed: MusicClip.enabled ? _tap : null,
                          icon: Icon(playing ? Iconsax.pause : Iconsax.play,
                              size: 22)),
                      Expanded(child: LayoutBuilder(builder: (context, box) {
                        void seek(double x) {
                          position = (x / box.maxWidth * _length)
                              .round()
                              .clamp(0, _length - 1)
                              .toInt();
                          if (ready) send('jump', position);
                        }

                        return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapUp: (d) => seek(d.localPosition.dx),
                            onHorizontalDragStart: (d) {
                              _seeking = true;
                              seek(d.localPosition.dx);
                            },
                            onHorizontalDragUpdate: (d) =>
                                seek(d.localPosition.dx),
                            onHorizontalDragEnd: (_) => _seeking = false,
                            onHorizontalDragCancel: () => _seeking = false,
                            child: ValueListenableBuilder<int>(
                                valueListenable: _position,
                                builder: (context, value, _) {
                                  final style = _artistStyle(context).copyWith(
                                      fontSize: TypographyTokens.fontSize1);
                                  return SizedBox(
                                      height: 54,
                                      child: Column(children: [
                                        const SizedBox(height: 20),
                                        KyronProgressBar(
                                            value: value / _length,
                                            minHeight: 4,
                                            color: scheme.primary),
                                        const SizedBox(height: 5),
                                        Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(_clock(value ~/ _rate),
                                                  style: style),
                                              Text(
                                                  '-${_clock(30 - value ~/ _rate)}',
                                                  style: style),
                                            ])
                                      ]));
                                }));
                      }))
                    ]),
                    if (widget.onChanged != null)
                      Row(children: [
                        if (song.timing != null)
                          TextButton(
                              onPressed: () => change(offset, !lyrics),
                              child:
                                  Text(lyrics ? 'Hide lyrics' : 'Show lyrics')),
                        const Spacer(),
                        IconButton(
                            onPressed: () => widget.onChanged!(null),
                            tooltip: 'Remove music',
                            icon: const Icon(Iconsax.close_circle_copy)),
                      ]),
                    if (widget.onChanged != null && song.limit > 0)
                      Column(children: [
                        Text(
                            'Clip  ${_clock(offset)} – ${_clock(offset + 30)}'),
                        Stack(alignment: Alignment.center, children: [
                          Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: SizedBox(
                                  width: double.infinity,
                                  height: 36,
                                  child: CustomPaint(
                                      painter: _Wave(
                                          song, offset, scheme.onSurface)))),
                          Slider(
                            activeColor: song.hosted
                                ? scheme.primary
                                : Colors.transparent,
                            inactiveColor:
                                song.hosted ? null : Colors.transparent,
                            thumbColor: scheme.onSurface,
                            value: offset.toDouble(),
                            max: song.limit.toDouble(),
                            divisions: song.limit,
                            onChanged: (v) => change(v.round(), lyrics),
                          )
                        ])
                      ]),
                    if (song is _ServerSong)
                      Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(song.credit,
                              style: Theme.of(context).textTheme.labelSmall)),
                    if ((song.id == 2 || song.id == 3) &&
                        widget.onChanged != null)
                      Text(
                          'Kevin MacLeod · incompetech.com/music/royalty-free/?isrc=${song.id == 2 ? "USUAN1400037" : "USUAN1400011"}\nCC BY 4.0 · creativecommons.org/licenses/by/4.0/\nMono excerpt · interactive scratching',
                          style: Theme.of(context).textTheme.labelSmall),
                  ],
                ))));
    if (!widget.autoplay || !MusicClip.enabled) return attachment;
    return Consumer(
        builder: (context, ref, child) {
          final saver =
              ref.watch(preferencesProvider.select((p) => p.dataSaver));
          final muted = ref.watch(videoMutedProvider);
          final enabled = !saver && !muted;
          if (_allowed != enabled) {
            _allowed = enabled;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _schedule();
            });
          }
          return child!;
        },
        child: attachment);
  }
}

// Flite SLT word boundaries, corrected for the lead-in trim in prepare_music.sh.
// The two tokens "did not" share a single printed contraction.
const _bautsch = '''
[00:01.020]<00:01.020>Should <00:01.560>auld
[00:02.330]<00:02.330>acquaintance <00:04.320>be <00:04.910>forgot
[00:06.020]<00:06.020>And <00:06.600>never
[00:07.910]<00:07.910>brought <00:08.510>to <00:09.010>mind
[00:10.740]<00:10.740>Should <00:11.280>auld
[00:12.050]<00:12.050>acquaintance <00:13.950>be <00:14.400>forgot
[00:15.600]<00:15.600>And <00:16.100>auld <00:17.300>lang <00:18.400>syne
[00:20.430]<00:20.430>For <00:21.020>auld <00:22.260>lang <00:23.370>syne
[00:24.400]<00:24.400>my <00:24.700>dear
[00:25.200]<00:25.200>For <00:25.800>auld <00:27.000>lang <00:28.200>syne
[00:30.020]<00:30.020>We’ll <00:30.610>take <00:31.250>a <00:31.500>cup
[00:32.200]<00:32.200>of <00:32.900>kindness <00:34.200>yet
[00:34.860]<00:34.860>For <00:35.400>auld <00:36.600>lang <00:37.850>syne
[00:39.700]
''';

final _timings = <int, LyricTimeline>{
  0: LyricTimeline.words(
      PreviewSong.songs[0].lines,
      [0, 5000, 10000, 15000, 20000, 25000, 30000, 35000, 40000, 45000],
      [
        [231, 348, 707, 744, 990],
        [5247, 5542, 5619, 6169],
        [10166, 10361, 10651, 11054, 11171],
        [15129, 15233, 15714, 15959, 16349],
        [20056, 20332, 20479, 20815],
        [25054, 25256, 25362, 25840],
        [30153, 30314, 30493, 30572, 30872, 31162],
        [35243, 35352, 35573, 35642, 36086, 36295],
        [40129, 40239, 40612, 40829]
      ],
      tailMs: 480),
  4: LyricTimeline.lrc(_bautsch, 42000),
};

class _Words extends StatefulWidget {
  const _Words(
      {required this.song,
      required this.position,
      required this.offset,
      required this.still});
  final PreviewSong song;
  final ValueNotifier<int> position;
  final int offset;
  final bool still;
  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> {
  LyricFrame get cue => widget.song.timing!
      .at(widget.offset * 1000 + widget.position.value ~/ 24);
  late LyricFrame active;
  void update() {
    final next = cue;
    if (next != active) setState(() => active = next);
  }

  @override
  void initState() {
    super.initState();
    active = cue;
    widget.position.addListener(update);
  }

  @override
  void didUpdateWidget(_Words old) {
    super.didUpdateWidget(old);
    if (old.position != widget.position) {
      old.position.removeListener(update);
      widget.position.addListener(update);
    }
    active = cue;
  }

  @override
  void dispose() {
    widget.position.removeListener(update);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = active.text;
    final match = active.end == 0 ? null : active;
    final style = TextStyle(
        fontSize: TypographyTokens.fontSize2,
        fontWeight: FontWeight.w500,
        height: 1.25,
        color: Theme.of(context).colorScheme.onSurface);
    final text = Text.rich(
        TextSpan(style: style, children: [
          if (match == null)
            TextSpan(text: line)
          else ...[
            TextSpan(text: line.substring(0, match.start)),
            TextSpan(
                text: line.substring(match.start, match.end),
                style: const TextStyle(color: Colors.black)),
            TextSpan(text: line.substring(match.end)),
          ]
        ]),
        maxLines: 2,
        overflow: TextOverflow.ellipsis);
    return AnimatedSwitcher(
        duration: Duration(milliseconds: widget.still ? 0 : 160),
        layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.topStart,
            children: [...previous, if (current != null) current]),
        transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
                position:
                    Tween<Offset>(begin: const Offset(0, .12), end: Offset.zero)
                        .animate(animation),
                child: child)),
        child: KeyedSubtree(
            key: ValueKey(line),
            child: NoteMarker.wrap(
                text,
                [
                  if (match != null)
                    (start: match.start, end: match.end, bits: 16)
                ],
                0,
                line.length)));
  }
}

String _clock(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, "0")}';

class _Wave extends CustomPainter {
  const _Wave(this.song, this.offset, this.color);
  final PreviewSong song;
  final int offset;
  final Color color;
  static const levels = [
    "cdd778687878bb97867777cebb77778689bc997868679eb786877779efb87787878fcb77686877bdeb8787787ced67777686",
    "ffedfffedeffeeeffedeffedeffedeffedeffedeffedfffedeffedeffedeffedeffedeffedeffedeffedfffedeffedeffede",
    "bbbcbadabccbcd9bdaccdcbbcbbaccccddcebdeebccdcebdddcbcbcbacdbbcbbadbdfaccbcdccdf88a98b8aab89b8aa89a64",
    "8999cc9a9889898969747879ace9a9996989977955876765677765568babbbbbacbbdadeeeccdeeefbcdded9ddbbefbdcdee",
    "0068ba9a8797cda888ccacee57c89996a97acb778888a7639faaab9ad8b8e9aa9a979d7ab889a7bc6dab9767899753210000"
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final bars =
        song is _ServerSong ? (song as _ServerSong).bars : levels[song.id];
    if (bars.isEmpty) return;
    final p = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width / 160;
    final faded = color.withValues(alpha: .24);
    for (int i = 0; i < bars.length; i++) {
      final t = (i + .5) / bars.length;
      final time = t * (song.limit + 30);
      final x = t * size.width;
      final digit = bars.codeUnitAt(i);
      final level = digit <= 57 ? digit - 48 : (digit | 32) - 87;
      final h = level * size.height / 32;
      p.color = time >= offset && time < offset + 30 ? color : faded;
      canvas.drawLine(
          Offset(x, size.height / 2 - h), Offset(x, size.height / 2 + h), p);
    }
  }

  @override
  bool shouldRepaint(_Wave old) =>
      old.offset != offset || old.song != song || old.color != color;
}

// Paint the grooves, glints and paper label on the same rotating surface.
class _Pressing extends CustomPainter {
  const _Pressing();

  @override
  void paint(Canvas canvas, Size size) =>
      _cached(canvas, size, "grooves", _draw);
  void _draw(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final p = Paint()..color = const Color(0xff09090a);
    canvas.drawCircle(center, r, p);
    p.style = PaintingStyle.stroke;
    p.strokeWidth = r / 140;
    p.color = const Color(0xff505052);
    canvas.drawCircle(center, r * .99, p);
    final rng = math.Random(31);
    for (var i = 48; i < 136; i++) {
      final radius = r * i / 140;
      final gap = i == 63 || i == 91 || i == 116;
      final opacity = gap ? .01 : rng.nextDouble() * .1;
      p.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(center, radius, p);
      if (gap) continue;
      final band = Rect.fromCircle(center: center, radius: radius);
      final sheen = .08 + rng.nextDouble() * .14;
      for (final axis in [-.87, .48, 2.27, 3.62]) {
        for (var j = 1; j <= 5; j++) {
          final width = j * (axis < 0 ? .075 : .052);
          final strength = axis == .48 || axis == 3.62 ? .58 : 1.0;
          p.color = Colors.white.withValues(alpha: strength * sheen / (j + 1));
          canvas.drawArc(band, axis - width, width * 2, false, p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Pressing oldDelegate) => false;
}

class _Record extends CustomPainter {
  const _Record(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final p = Paint()..color = ink;
    canvas.drawCircle(center, r * .292, p);
    p.style = PaintingStyle.stroke;
    p.strokeWidth = .5;
    p.color = Colors.white38;
    canvas.drawCircle(center, r * .275, p);
    canvas.drawCircle(center, r * .115, p);
    p.color = Colors.white70;
    for (var i = 0; i < 4; i++) {
      final y = r * (.16 + i * .021);
      final x = r * (.12 - i * .012);
      canvas.drawLine(center + Offset(-x, y), center + Offset(x, y), p);
    }
    p.style = PaintingStyle.fill;
    p.color = const Color(0xffe7d8bd);
    canvas.drawCircle(center - Offset(0, r * .19), r * .045, p);
    p.color = Colors.black;
    canvas.drawCircle(center, r * .026, p);
  }

  @override
  bool shouldRepaint(_Record oldDelegate) => ink != oldDelegate.ink;
}
