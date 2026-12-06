// Search your entries (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 10):
// the writer's own entries only (search_journal_entries is owner-only), on
// the server, so it needs a connection. Nothing searched is logged.
import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/notes/note_date_sections.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/feedback/empty_state.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/journal_note.dart';
import '../providers/journal_sync.dart';
import '../providers/reflection_journal_providers.dart';

/// The one search field, atop the Entries tab.
class JournalSearchField extends StatelessWidget {
  const JournalSearchField({super.key, required this.controller, required this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppContentWidth.padded(context, const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.xs)),
    child: SearchFormField(
      controller: controller,
      hintText: 'Search your entries',
      // A journal's words: the keyboard neither learns nor suggests them.
      privateKeyboard: true,
      inputFormatters: [LengthLimitingTextInputFormatter(200)],
      onChanged: onChanged,
      onClearPressed: () => onChanged(''),
    ),
  );
}

/// What matches [query], newest first, 20 at a time.
class JournalSearchResults extends ConsumerStatefulWidget {
  const JournalSearchResults({super.key, required this.query, required this.onOpen});
  final String query;
  final ValueChanged<String> onOpen;

  static const debounce = Duration(milliseconds: 300);

  @override
  ConsumerState<JournalSearchResults> createState() => _JournalSearchResultsState();
}

class _JournalSearchResultsState extends ConsumerState<JournalSearchResults> {
  Timer? _wait;
  List<JournalSearchHit> _hits = const [];
  bool _hasMore = false;
  bool _loading = true;
  bool _failed = false;
  bool _loadingMore = false;
  int _asked = 0;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(JournalSearchResults old) {
    super.didUpdateWidget(old);
    if (old.query.trim() != widget.query.trim()) _schedule();
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _schedule() {
    _wait?.cancel();
    _wait = Timer(JournalSearchResults.debounce, _run);
  }

  Future<void> _run() async {
    final ask = ++_asked;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref.read(reflectionJournalRepositoryProvider).searchEntries(widget.query.trim());
      if (!mounted || ask != _asked) return;
      setState(() {
        _hits = page.results;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || ask != _asked) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  Future<void> _more() async {
    if (_loadingMore || _hits.isEmpty) return;
    final ask = _asked;
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(reflectionJournalRepositoryProvider)
          .searchEntries(widget.query.trim(), before: _hits.last.summary.createdAt);
      if (!mounted || ask != _asked) return;
      final seen = {for (final h in _hits) h.summary.id};
      setState(() {
        _hits = [..._hits, for (final h in page.results) if (!seen.contains(h.summary.id)) h];
        _hasMore = page.hasMore;
      });
    } catch (_) {
      if (mounted) context.showErrorSnackbar('Search needs a connection.');
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(journalPendingEntriesProvider).isNotEmpty;
    final note = pending
        ? Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, Spacing.sm),
            child: Text(
              "Entries not saved yet aren't searched until they are.",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          )
        : null;
    if (_loading && _hits.isEmpty) {
      return const Center(child: CircularProgressIndicator(semanticsLabel: 'Searching'));
    }
    if (_failed) {
      return _centred(EmptyStateWidget(
        type: EmptyStateType.noInternet,
        title: 'Search needs a connection.',
        subtitle: 'Your entries are still here when you clear the search.',
        actionLabel: 'Try again',
        onAction: _run,
      ));
    }
    if (_hits.isEmpty) {
      return _centred(Column(mainAxisSize: MainAxisSize.min, children: [
        const EmptyStateWidget(type: EmptyStateType.noResults, title: 'No matches', subtitle: 'Try a different word.'),
        if (note != null) note,
      ]));
    }
    final now = DateTime.now();
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: AppContentWidth.padded(context, const EdgeInsets.only(bottom: 96)),
      children: [
        if (note != null) note,
        AnimatedKeyedColumn(children: [
          for (var i = 0; i < _hits.length; i++)
            JournalSearchHitRow(
              key: ValueKey('journal-hit-${_hits[i].summary.id}'),
              hit: _hits[i],
              query: widget.query.trim(),
              now: now,
              last: i == _hits.length - 1,
              onTap: () => widget.onOpen(_hits[i].summary.id),
            ),
        ]),
        if (_hasMore)
          Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: Center(
              child: AppButton(label: 'Show more', variant: ButtonVariant.outline, onPressed: _loadingMore ? null : _more),
            ),
          ),
      ],
    );
  }

  /// Scrolls, so large text never runs off the screen.
  Widget _centred(Widget child) => LayoutBuilder(
    builder: (context, c) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: c.maxHeight),
        child: Center(child: Padding(padding: Spacing.horizontalMd, child: child)),
      ),
    ),
  );
}

/// One hit: its title, the day written, and the words around the match
/// with the match in bold. Read by a screen reader as one line.
class JournalSearchHitRow extends StatelessWidget {
  const JournalSearchHitRow({
    super.key,
    required this.hit,
    required this.query,
    required this.now,
    required this.last,
    required this.onTap,
  });

  final JournalSearchHit hit;
  final String query;
  final DateTime now;
  final bool last;
  final VoidCallback onTap;

  /// [text] in spans, every case-insensitive match of [query] bold.
  static List<TextSpan> highlight(String text, String query, TextStyle bold) {
    if (query.isEmpty) return [TextSpan(text: text)];
    final lower = text.toLowerCase();
    final q = query.toLowerCase();
    final out = <TextSpan>[];
    var from = 0;
    while (true) {
      final at = lower.indexOf(q, from);
      if (at < 0 || q.isEmpty) break;
      if (at > from) out.add(TextSpan(text: text.substring(from, at)));
      out.add(TextSpan(text: text.substring(at, at + q.length), style: bold));
      from = at + q.length;
    }
    if (from < text.length) out.add(TextSpan(text: text.substring(from)));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final title = hit.summary.displayTitle;
    final date = noteRowDate(hit.summary.createdAt, now);
    final excerpt = hit.excerpt;
    final body = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant) ?? const TextStyle();
    return Semantics(
      button: true,
      label: [title, date, excerpt].where((p) => p.trim().isNotEmpty).join(', '),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5))),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium),
            Text(date, style: text.bodySmall?.copyWith(color: scheme.outline)),
            if (excerpt.isNotEmpty) ...[
              const SizedBox(height: Spacing.xs),
              RichText(
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(context),
                text: TextSpan(style: body, children: highlight(excerpt, query, body.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface))),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}
