import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';

// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../providers/feed_provider.dart';
import '../providers/search_provider.dart';
import '../routes.dart';
import '../widgets/person_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/list_controls.dart';
import '../widgets/post_card.dart';
import '../widgets/search_filter_sheet.dart';
import '../widgets/kyron_app_bar.dart';

/// Finding people and posts.
class SearchScreen extends ConsumerStatefulWidget {
  /// Searched for as the screen opens, with the keyboard left down: the
  /// reader chose these words already, in a post.
  final String? initialQuery;

  const SearchScreen({super.key, this.initialQuery});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    final query = widget.initialQuery?.trim();
    if (query != null && query.isNotEmpty) {
      _controller.text = query;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(searchProvider.notifier).query(query);
      });
      return;
    }
    // The screen exists to be typed into, so it opens with the keyboard up.
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);

    return Scaffold(
      appBar: KyronAppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy),
          onPressed: () => Navigator.pop(context),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        titleSpacing: 0,
        // The field is inset from the trailing edge rather than running into
        // it: the previous one sat flush against the screen edge, so its
        // clear button had no margin at all.
        title: Padding(
          padding: const EdgeInsets.only(right: SpacingTokens.space12),
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            textInputAction: TextInputAction.search,
            onChanged: notifier.query,
            style: const TextStyle(fontSize: TypographyTokens.fontSize4),
            decoration: InputDecoration(
              hintText: switch (state.mode) {
                SearchMode.people => AppLocalizations.of(context)
                    .ui('ui_search_people', 'Search people'),
                SearchMode.posts => AppLocalizations.of(context)
                    .ui('ui_search_posts', 'Search posts'),
                SearchMode.all =>
                  AppLocalizations.of(context).ui('ui_share_search', 'Search'),
              },
              // No padding of its own any more. This field was the one that
              // looked right, so its height became the theme's -- and a field
              // that restates it is a field that drifts away from it again.
              prefixIcon: const Icon(Iconsax.search_normal_1_copy, size: 19),
              // Matching the design system's field height. Written out rather
              // than read from it because these are the icon boxes, not the
              // field: they have to agree with it, and a box shorter than the
              // field pulls the glyph off centre.
              prefixIconConstraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 44,
              ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 44,
              ),
              suffixIcon: _Trailing(
                showClear: !state.isIdle,
                filterCount: state.filters.count,
                onClear: () {
                  _controller.clear();
                  notifier.clear();
                },
                onFilter: () => SearchFilterSheet.show(
                  context,
                  filters: state.filters,
                  onApply: notifier.setFilters,
                ),
              ),
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: _Modes(
            mode: state.mode,
            filters: state.filters,
            onSelect: notifier.setMode,
            onClearFilters: () => notifier.setFilters(const SearchFilters()),
          ),
        ),
      ),
      body: SafeArea(child: _body(state)),
    );
  }

  Widget _body(SearchState state) {
    final notifier = ref.read(searchProvider.notifier);

    if (state.isIdle) {
      return EmptyState(
        art: state.mode == SearchMode.posts ? EmptyArt.posts : EmptyArt.people,
        title: switch (state.mode) {
          SearchMode.people => AppLocalizations.of(context)
              .ui('ui_find_people_on_kyron', 'Find people on Kyron'),
          SearchMode.posts => AppLocalizations.of(context)
              .ui('ui_search_everything_posted', 'Search everything posted'),
          SearchMode.all => AppLocalizations.of(context)
              .ui('ui_search_everything', 'Search all of Kyron'),
        },
        detail: switch (state.mode) {
          SearchMode.people => AppLocalizations.of(context).ui(
              'ui_search_by_handle_or_display_name',
              'Search by handle or display name.'),
          SearchMode.posts => AppLocalizations.of(context).ui(
              'ui_words_or_filter',
              'Words, or a filter — an account, a date range, or what a post carries.'),
          SearchMode.all => AppLocalizations.of(context).ui(
              'ui_search_everything_detail',
              'People and posts together — words, or a filter.'),
        },
      );
    }
    if (state.isTooShort) {
      return EmptyState(
        art: EmptyArt.drafts,
        title: AppLocalizations.of(context).literalkeepTyping,
        detail: AppLocalizations.of(context)
            .ui('ui_two_characters_or_more', 'Two characters or more.'),
      );
    }
    if (state.error != null) {
      return EmptyState.failed(
        title: AppLocalizations.of(context).literalsearchFailed,
        detail: state.error!,
        onAction: notifier.retry,
      );
    }
    if (state.isSearching && state.results.isEmpty && state.posts.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }
    if (state.foundNothing) {
      final what = state.query.trim();
      return EmptyState(
        art: EmptyArt.noMatch,
        title: AppLocalizations.of(context).literalnothingMatched,
        detail: what.isEmpty
            ? AppLocalizations.of(context).ui(
                'ui_no_posts_match_filters', 'No posts match those filters.')
            : AppLocalizations.of(context).nothingMatchesQuery(what),
      );
    }

    if (state.mode == SearchMode.posts) {
      return ListView.builder(
        itemCount: state.posts.length,
        itemBuilder: (context, index) => PostCard(
          post: state.posts[index],
          source: PostListSource.recent,
          highlightQuery: state.query,
        ),
      );
    }

    if (state.mode == SearchMode.all) {
      return ListView(
        children: [
          for (final person in state.results)
            PersonTile(
              person: person,
              onOpen: () => openProfile(
                context,
                username: person.username,
                userId: person.id,
              ),
            ),
          for (final post in state.posts)
            PostCard(
              post: post,
              source: PostListSource.recent,
              highlightQuery: state.query,
            ),
        ],
      );
    }

    return ListView.separated(
      itemCount: state.results.length,
      separatorBuilder: (context, _) => Divider(
        height: 1,
        thickness: 0.5,
        indent: SpacingTokens.space16 + 48 + SpacingTokens.space12,
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.12),
      ),
      itemBuilder: (context, index) {
        final person = state.results[index];
        return PersonTile(
          person: person,
          onOpen: () => openProfile(
            context,
            username: person.username,
            userId: person.id,
          ),
        );
      },
    );
  }
}

/// Clear and filter, at the trailing edge of the field.
class _Trailing extends StatelessWidget {
  final bool showClear;
  final int filterCount;
  final VoidCallback onClear;
  final VoidCallback onFilter;

  const _Trailing({
    required this.showClear,
    required this.filterCount,
    required this.onClear,
    required this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showClear)
          _Tap(
            tooltip:
                AppLocalizations.of(context).ui('ui_search_clear', 'Clear'),
            onTap: onClear,
            child: Icon(
              Iconsax.close_circle_copy,
              size: 17,
              color: scheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        _Tap(
          tooltip:
              AppLocalizations.of(context).ui('ui_search_filters', 'Filters'),
          onTap: onFilter,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Iconsax.setting_4_copy,
                size: 18,
                color: filterCount > 0
                    ? scheme.primary
                    : scheme.onSurface.withValues(alpha: 0.6),
              ),
              // A count, not a dot: how many filters are on is the thing
              // worth knowing before opening the sheet again.
              if (filterCount > 0)
                Positioned(
                  right: -5,
                  top: -4,
                  child: Container(
                    width: 13,
                    height: 13,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$filterCount',
                      style: TextStyle(
                        fontSize: TypographyTokens.fontSize0,
                        fontWeight: FontWeight.w700,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: SpacingTokens.space8),
      ],
    );
  }
}

class _Tap extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  const _Tap({required this.tooltip, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(width: 32, height: 32, child: Center(child: child)),
        ),
      ),
    );
  }
}

/// All / People / Posts, plus the chips for whatever filters are on. The
/// same chips the messages screen uses, so every list's pills read alike.
class _Modes extends StatelessWidget {
  final SearchMode mode;
  final SearchFilters filters;
  final ValueChanged<SearchMode> onSelect;
  final VoidCallback onClearFilters;

  const _Modes({
    required this.mode,
    required this.filters,
    required this.onSelect,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpacingTokens.space4),
      child: ListChipRow(
        children: [
          for (final option in SearchMode.values) ...[
            if (option != SearchMode.values.first)
              const SizedBox(width: SpacingTokens.space8),
            ListChip(
              label: switch (option) {
                SearchMode.all => 'All',
                SearchMode.people => 'People',
                SearchMode.posts => 'Posts',
              },
              selected: option == mode,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelect(option);
              },
            ),
          ],
          if (!filters.isEmpty) ...[
            const SizedBox(width: SpacingTokens.space8),
            SizedBox(
              height: 22,
              child: VerticalDivider(
                width: SpacingTokens.space8,
                color: scheme.outline.withValues(alpha: 0.3),
              ),
            ),
          ],
          for (final chip in describeFilters(filters)) ...[
            const SizedBox(width: SpacingTokens.space8),
            ListChip(
              label: chip,
              selected: true,
              onTap: () {
                HapticFeedback.selectionClick();
                onClearFilters();
              },
            ),
          ],
        ],
      ),
    );
  }
}
