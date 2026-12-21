import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../providers/api_client_provider.dart';
import '../providers/feed_provider.dart';
import '../utils/api_error_message.dart';
import 'hairline.dart';
import 'kyron_app_bar.dart';
import 'post_list_view.dart';
import 'selection_menu.dart';
import 'toast.dart';

typedef _Folder = ({String id, String name, int count});

_Folder _parse(dynamic data) => (
      id: data['id'] as String,
      name: data['name'] as String,
      count: data['_count']?['saves'] as int? ?? 0
    );

final _folders = FutureProvider.autoDispose<List<_Folder>>((ref) async {
  final changes = ref.watch(saveChangesProvider);
  changes.addListener(ref.invalidateSelf);
  ref.onDispose(() => changes.removeListener(ref.invalidateSelf));
  final result = await ref
      .watch(apiClientProvider)
      .dio
      .get<List<dynamic>>('/feed/folders');
  return result.data!.map(_parse).toList();
});

Future<_Folder?> _edit(BuildContext context, [_Folder? folder]) async {
  final container = ProviderScope.containerOf(context, listen: false);
  var name = folder?.name ?? '';
  final value = await showDialog<String>(
      context: context,
      builder: (dialog) => StatefulBuilder(
          builder: (context, update) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(RadiusTokens.radius16)),
                title: Text(folder == null ? 'New folder' : 'Rename folder'),
                content: TextFormField(
                    initialValue: name,
                    autofocus: true,
                    maxLength: 48,
                    decoration: const InputDecoration(hintText: 'Folder name'),
                    onChanged: (v) => update(() => name = v),
                    onFieldSubmitted: (v) {
                      if (v.trim().isNotEmpty) Navigator.pop(dialog, v.trim());
                    }),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialog),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: name.trim().isEmpty
                          ? null
                          : () => Navigator.pop(dialog, name.trim()),
                      child: Text(folder == null ? 'Create' : 'Rename'))
                ],
              )));
  if (value == null || !context.mounted) return null;
  final dio = container.read(apiClientProvider).dio;
  final body = {'name': value};
  final response = folder == null
      ? await dio.post('/feed/folders', data: body)
      : await dio.patch('/feed/folders/${folder.id}', data: body);
  container.invalidate(_folders);
  return _parse(response.data);
}

void _error(BuildContext context, Object error) {
  if (context.mounted)
    Toast.show(context, describeApiError(error, sessionIsLive: true));
}

class _Label extends StatelessWidget {
  const _Label(this.folder);
  final _Folder? folder;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(children: [
      Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
              color: scheme.onSurface.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(RadiusTokens.radiusSm)),
          child: Icon(folder == null ? Iconsax.add_copy : Iconsax.folder_copy,
              color: scheme.onSurface.withValues(alpha: 0.68), size: 20)),
      const SizedBox(width: SpacingTokens.space12),
      Expanded(
          child: Text(folder?.name ?? 'New',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: TypographyTokens.fontSize2,
                  fontWeight: FontWeight.w600))),
    ]);
  }
}

Future<void> showSaveFolders(BuildContext anchor, String postId) async {
  final container = ProviderScope.containerOf(anchor, listen: false);
  final dio = container.read(apiClientProvider).dio;
  final path = '/feed/posts/$postId/folder';
  try {
    final results = await Future.wait<dynamic>([
      dio.get<List<dynamic>>('/feed/folders'),
      dio.get<Map<String, dynamic>>(path)
    ]);
    if (!anchor.mounted) return;
    final folders = (results.first.data as List).map(_parse);
    final current = results.last.data['folderId'] as String?;
    final box = anchor.findRenderObject() as RenderBox;
    final bounds = box.localToGlobal(Offset.zero) & box.size;
    final scheme = Theme.of(anchor).colorScheme;
    final selected = await showDialog<String>(
      context: anchor,
      barrierColor: Colors.transparent,
      useSafeArea: false,
      builder: (context) {
        final screen = MediaQuery.sizeOf(context);
        final safe = MediaQuery.paddingOf(context);
        const margin = SpacingTokens.space8;
        const gap = SpacingTokens.space4;
        final above = bounds.top - safe.top - margin - gap;
        final below =
            screen.height - safe.bottom - margin - bounds.bottom - gap;
        final openAbove = below < 220 && above > below;
        final right = (screen.width - bounds.right).clamp(
          safe.right + margin,
          (screen.width - safe.left - margin - 224)
              .clamp(safe.right + margin, double.infinity),
        );
        return Stack(children: [
          Positioned(
            right: right.toDouble(),
            top: openAbove ? null : bounds.bottom + gap,
            bottom: openAbove ? screen.height - bounds.top + gap : null,
            child: Semantics(
              label: 'Save to folder',
              namesRoute: true,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (screen.width - safe.horizontal - margin * 2)
                      .clamp(0.0, 224.0),
                  maxHeight:
                      (openAbove ? above : below).clamp(0.0, screen.height),
                ),
                child: SelectionMenuSurface(
                  child: SingleChildScrollView(
                    child: Semantics(
                        container: true,
                        explicitChildNodes: true,
                        role: SemanticsRole.menu,
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          for (final folder in folders) ...[
                            PopupMenuItem(
                                value: folder.id,
                                height: 64,
                                child: Row(children: [
                                  Expanded(child: _Label(folder)),
                                  if (current == folder.id)
                                    Icon(Iconsax.tick_circle,
                                        size: 18, color: scheme.primary)
                                ])),
                            const Hairline(),
                          ],
                          const PopupMenuItem(
                              value: 'new', height: 64, child: _Label(null)),
                          if (current != null) const Hairline(),
                          if (current != null)
                            const PopupMenuItem(
                                value: 'remove',
                                child: Text('Remove from folder')),
                        ])),
                  ),
                ),
              ),
            ),
          ),
        ]);
      },
    );

    if (!anchor.mounted || selected == null || selected == current) return;
    final target = selected == 'new'
        ? await _edit(anchor)
        : selected == 'remove'
            ? null
            : folders.firstWhere((f) => f.id == selected);
    if (target == null && selected != 'remove') return;
    if (target == null) {
      await dio.delete(path);
    } else {
      await dio.put('$path/${target.id}');
    }
    if (anchor.mounted)
      Toast.show(anchor,
          target == null ? 'Removed from folder' : 'Saved to ${target.name}');
    container.read(saveChangesProvider).publish(postId, true, target?.id);
  } catch (e) {
    _error(anchor, e);
  }
}

class SaveFolderList extends ConsumerWidget {
  const SaveFolderList({super.key});

  Future<void> _manage(BuildContext context, WidgetRef ref, _Folder? folder,
      {bool delete = false}) async {
    try {
      if (!delete) {
        await _edit(context, folder);
        return;
      }
      final ok = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(RadiusTokens.radius16)),
                  title: const Text('Delete folder?'),
                  content: const Text('Your posts will stay in Saved.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialog),
                        child: const Text('Cancel')),
                    TextButton(
                        onPressed: () => Navigator.pop(dialog, true),
                        child: const Text('Delete')),
                  ]));
      if (ok != true || !context.mounted) return;
      await ref
          .read(apiClientProvider)
          .dio
          .delete('/feed/folders/${folder!.id}');
      if (context.mounted) ref.invalidate(_folders);
    } catch (e) {
      _error(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(_folders).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(
              child: TextButton(
                  onPressed: () => ref.invalidate(_folders),
                  child: const Text('Retry loading folders'))),
          data: (folders) => RefreshIndicator(
              onRefresh: () => ref.refresh(_folders.future),
              child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: folders.length + 1,
                  separatorBuilder: (_, __) => const RuleLine(),
                  itemBuilder: (context, i) {
                    if (i == folders.length)
                      return ListTile(
                          minTileHeight: 64,
                          title: const _Label(null),
                          onTap: () => _manage(context, ref, null));
                    final folder = folders[i];
                    return ListTile(
                        minTileHeight: 64,
                        title: _Label(folder),
                        trailing:
                            Row(mainAxisSize: MainAxisSize.min, children: [
                          Text('${folder.count}',
                              style: Theme.of(context).textTheme.bodySmall),
                          PopupMenuButton<String>(
                              icon: const Icon(Iconsax.more_copy, size: 20),
                              onSelected: (action) => _manage(
                                  context, ref, folder,
                                  delete: action == 'delete'),
                              itemBuilder: (_) => const [
                                    PopupMenuItem(
                                        value: 'rename', child: Text('Rename')),
                                    PopupMenuItem(
                                        value: 'delete', child: Text('Delete')),
                                  ]),
                        ]),
                        onTap: () {
                          final source = PostListSource.folder(folder.id);
                          ref.invalidate(postListProvider(source));
                          Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                  builder: (_) => Scaffold(
                                      appBar: KyronAppBar(
                                          leading: IconButton(
                                              icon: const Icon(
                                                  Iconsax.arrow_left_copy),
                                              onPressed: () =>
                                                  Navigator.pop(context)),
                                          title: Text(folder.name,
                                              overflow: TextOverflow.ellipsis)),
                                      body: SafeArea(
                                          child: PostListView(
                                              source: source,
                                              emptyTitle: 'No posts yet',
                                              emptyDetail:
                                                  'Long press Save on a post to add it here.')))));
                        });
                  })),
        );
  }
}
