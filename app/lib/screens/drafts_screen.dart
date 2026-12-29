import '../l10n/app_localizations.dart';

// lib/screens/drafts_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../models/composer_model.dart';
import '../providers/composer_provider.dart';
import '../services/draft_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/kyron_app_bar.dart';

/// Everything written and not sent.
class DraftsScreen extends ConsumerStatefulWidget {
  const DraftsScreen({super.key});

  @override
  ConsumerState<DraftsScreen> createState() => _DraftsScreenState();
}

class _DraftsScreenState extends ConsumerState<DraftsScreen> {
  // Through the provider rather than the singleton, so the store this reads
  // is the one the composer writes to under an override.
  DraftService get _service => ref.read(draftServiceProvider);
  late Future<List<ComposerDraft>> _drafts = _service.allDrafts();

  void _reload() => setState(() => _drafts = _service.allDrafts());

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: KyronAppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy),
          onPressed: () => Navigator.pop(context),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        title: Text(AppLocalizations.of(context).drafts),
      ),
      body: SafeArea(
        child: FutureBuilder<List<ComposerDraft>>(
          future: _drafts,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            final drafts = snapshot.data!;
            if (drafts.isEmpty) {
              return Center(
                child: EmptyState(
                  art: EmptyArt.drafts,
                  title: AppLocalizations.of(context).literalnoDrafts,
                  detail: AppLocalizations.of(context).ui(
                    'draft_close_composer_detail',
                    'Close the composer with something written and you will be offered a draft.',
                  ),
                ),
              );
            }

            return ListView.separated(
              itemCount: drafts.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: scheme.outline.withValues(alpha: 0.15),
              ),
              itemBuilder: (context, index) {
                final draft = drafts[index];
                return Dismissible(
                  key: ValueKey(draft.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    color: scheme.error,
                    padding: const EdgeInsets.only(
                      right: SpacingTokens.space20,
                    ),
                    child: const Icon(Iconsax.trash_copy, color: Colors.white),
                  ),
                  onDismissed: (_) async {
                    await _service.deleteDraft(draft.id!);
                    _reload();
                  },
                  child: ListTile(
                    title: Text(
                      _summary(draft),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: draft.content.trim().isEmpty
                          ? TextStyle(
                              fontStyle: FontStyle.italic,
                              color: scheme.onSurfaceVariant,
                            )
                          : null,
                    ),
                    subtitle: Text(_when(draft.updatedAt)),
                    onTap: () => _open(draft),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _open(ComposerDraft draft) {
    // Adopting the id, so saving updates this draft rather than adding a
    // second copy of it every time it is opened.
    _service.currentDraftId = draft.id;
    ref.read(composerProvider.notifier).restore(draft);
    Navigator.pop(context, draft);
  }

  /// What to show for a draft with nothing typed in it yet.
  ///
  /// A poll can be filled in before its question is, and a row with an empty
  /// title reads as a draft that lost its contents.
  String _summary(ComposerDraft draft) {
    final text = draft.content.trim();
    if (text.isNotEmpty) return text;
    if (draft.note != null) return draft.note!.summary;
    final music = draft.music;
    if (music != null) {
      final label = music.lyrics ? 'Music with lyrics' : 'Music';
      final minutes = music.offset ~/ 60;
      final seconds = (music.offset % 60).toString().padLeft(2, '0');
      return '$label · $minutes:$seconds';
    }
    if (draft.poll != null) {
      return AppLocalizations.of(context)
          .ui('draft_poll_empty', 'A poll, with no question yet');
    }
    if (draft.quoting != null) {
      return AppLocalizations.of(context)
          .ui('draft_quote_empty', 'A quote, with nothing written yet');
    }
    return AppLocalizations.of(context)
        .ui('draft_nothing_empty', 'Nothing written yet');
  }

  String _when(DateTime at) {
    final d = DateTime.now().difference(at);
    final l10n = AppLocalizations.of(context);
    if (d.inMinutes < 1) return l10n.ui('draft_just_now', 'Just now');
    if (d.inHours < 1) {
      return l10n
          .ui('draft_minutes_ago', '{minutes} minutes ago')
          .replaceFirst('{minutes}', '${d.inMinutes}');
    }
    if (d.inDays < 1) {
      return l10n
          .ui('draft_hours_ago', '{hours} hours ago')
          .replaceFirst('{hours}', '${d.inHours}');
    }
    if (d.inDays < 7) {
      return l10n
          .ui('draft_days_ago', '{days} days ago')
          .replaceFirst('{days}', '${d.inDays}');
    }
    return '${at.day}/${at.month}/${at.year}';
  }
}
