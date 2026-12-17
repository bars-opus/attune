// Search for a notes screen (owner 2026-12-06): one search for both
// journals. The search circle turns the app bar into the field; the page
// shows a prompt, then rows shaped like results while they come, then the
// matches newest first, 20 at a time, the matched words in bold. Each
// journal supplies its own fetch and row; everything else is shared here.
import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/feedback/empty_state.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The search field, in the app bar in place of the title while a notes
/// screen is in search: focused, with clear, the keyboard's Search key and
/// Cancel. The keyboard neither learns nor suggests what is typed.
class NoteSearchField extends StatelessWidget {
  const NoteSearchField({
    super.key,
    required this.hintText,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onCancel,
  });
  final String hintText;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => SearchFormField(
    controller: controller,
    hintText: hintText,
    autofocus: true,
    privateKeyboard: true,
    textInputAction: TextInputAction.search,
    inputFormatters: [LengthLimitingTextInputFormatter(200)],
    onChanged: onChanged,
    onFieldSubmitted: onSubmitted,
    onClearPressed: () => onChanged(''),
    onCancelPressed: onCancel,
  );
}

/// Search before anything is typed: what it covers, in the list's place.
class NoteSearchPrompt extends StatelessWidget {
  const NoteSearchPrompt({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: c.maxHeight * 0.6),
        child: Center(
          child: Padding(
            padding: Spacing.horizontalMd,
            child: EmptyStateWidget(
              type: EmptyStateType.custom,
              icon: Icons.search_rounded,
              title: title,
              subtitle: subtitle,
            ),
          ),
        ),
      ),
    ),
  );
}

/// One page of matches.
typedef NoteSearchPage<T> = ({List<T> hits, bool hasMore});

/// What matches [query], newest first, a page at a time: a pause after
/// typing, then [fetch] (with the last hit shown, for the next page).
class NoteSearchResults<T> extends StatefulWidget {
  const NoteSearchResults({
    super.key,
    required this.query,
    required this.fetch,
    required this.idOf,
    required this.rowBuilder,
    required this.failedSubtitle,
    this.runNow = 0,
    this.note,
  });
  final String query;
  final Future<NoteSearchPage<T>> Function(String query, T? after) fetch;
  final String Function(T hit) idOf;
  final Widget Function(BuildContext context, T hit, bool last) rowBuilder;

  /// Under "Search needs a connection.": where the notes still are.
  final String failedSubtitle;

  /// Bumped to search again at once, without the typing pause: the
  /// keyboard's Search key, and coming back from a note (it may have
  /// changed).
  final int runNow;

  /// A line above the results (and under No matches), when there is one.
  final Widget? note;

  static const debounce = Duration(milliseconds: 300);

  @override
  State<NoteSearchResults<T>> createState() => _NoteSearchResultsState<T>();
}

class _NoteSearchResultsState<T> extends State<NoteSearchResults<T>> {
  Timer? _wait;
  List<T> _hits = const [];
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
  void didUpdateWidget(NoteSearchResults<T> old) {
    super.didUpdateWidget(old);
    if (old.runNow != widget.runNow) {
      _wait?.cancel();
      _run();
    } else if (old.query.trim() != widget.query.trim()) {
      _schedule();
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _schedule() {
    _wait?.cancel();
    _wait = Timer(NoteSearchResults.debounce, _run);
  }

  Future<void> _run() async {
    final ask = ++_asked;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await widget.fetch(widget.query.trim(), null);
      if (!mounted || ask != _asked) return;
      setState(() {
        _hits = page.hits;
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
      final page = await widget.fetch(widget.query.trim(), _hits.last);
      if (!mounted || ask != _asked) return;
      final seen = {for (final h in _hits) widget.idOf(h)};
      setState(() {
        _hits = [..._hits, for (final h in page.hits) if (!seen.contains(widget.idOf(h))) h];
        _hasMore = page.hasMore;
      });
    } catch (_) {
      if (mounted) context.showErrorSnackbar(AppLocalizations.of(context)!.core_searchNeedsConnection);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    if (_loading && _hits.isEmpty) {
      return const NoteSearchSkeleton();
    }
    if (_failed) {
      return _centred(EmptyStateWidget(
        type: EmptyStateType.noInternet,
        title: AppLocalizations.of(context)!.core_searchNeedsConnection,
        subtitle: widget.failedSubtitle,
        actionLabel: AppLocalizations.of(context)!.errorRetry,
        onAction: _run,
      ));
    }
    if (_hits.isEmpty) {
      return _centred(Column(mainAxisSize: MainAxisSize.min, children: [
        EmptyStateWidget(type: EmptyStateType.noResults, title: AppLocalizations.of(context)!.emptyStateNoResultsTitle, subtitle: AppLocalizations.of(context)!.core_searchNoMatches),
        if (note != null) note,
      ]));
    }
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: AppContentWidth.padded(context, const EdgeInsets.only(bottom: 96)),
      children: [
        // A new search over the last one's hits: a thin line, not a spinner.
        SizedBox(
          height: 2,
          child: _loading ? LinearProgressIndicator(semanticsLabel: AppLocalizations.of(context)!.core_searching) : null,
        ),
        if (note != null) note,
        AnimatedKeyedColumn(children: [
          for (var i = 0; i < _hits.length; i++)
            KeyedSubtree(
              key: ValueKey('note-hit-${widget.idOf(_hits[i])}'),
              child: widget.rowBuilder(context, _hits[i], i == _hits.length - 1),
            ),
        ]),
        if (_hasMore)
          Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: Center(
              child: AppButton(label: AppLocalizations.of(context)!.core_searchShowMore, variant: ButtonVariant.outline, onPressed: _loadingMore ? null : _more),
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

/// The first results on their way: rows shaped like hits (a title, a date
/// line, two lines of excerpt), not a spinner (owner 2026-12-06).
class NoteSearchSkeleton extends StatelessWidget {
  const NoteSearchSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final divider = Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5);
    return Semantics(
      label: AppLocalizations.of(context)!.core_searching,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: AppContentWidth.padded(context, EdgeInsets.zero),
          children: [
            for (final (i, w) in const [0.55, 0.4, 0.62, 0.48, 0.35].indexed)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
                decoration: BoxDecoration(border: i == 4 ? null : Border(bottom: BorderSide(color: divider))),
                child: Column(children: [
                  SchimmerSkeletonBar(widthFactor: w, barHeight: 14),
                  const SchimmerSkeletonBar(widthFactor: 0.22, barHeight: 10, lineHeight: 16),
                  const SizedBox(height: Spacing.xs),
                  const SchimmerSkeletonBar(widthFactor: 1, barHeight: 10, lineHeight: 16),
                  const SchimmerSkeletonBar(widthFactor: 0.7, barHeight: 10, lineHeight: 16),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

/// One hit: its title, a line under it (the day; for a plan, its category
/// too), and the words around the match with the match in bold. Read by a
/// screen reader as one line.
class NoteSearchHitRow extends StatelessWidget {
  const NoteSearchHitRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.excerpt,
    required this.query,
    required this.last,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final String excerpt;
  final String query;
  final bool last;
  final VoidCallback onTap;

  /// At the end of the title line, e.g. a plan's "new from your partner"
  /// dot.
  final Widget? trailing;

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
    final body = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant) ?? const TextStyle();
    final heading = Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium);
    return Semantics(
      button: true,
      label: [title, subtitle, excerpt].where((p) => p.trim().isNotEmpty).join(', '),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5))),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (trailing == null)
              heading
            else
              Row(children: [Expanded(child: heading), const SizedBox(width: Spacing.xs), trailing!]),
            Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall?.copyWith(color: scheme.outline)),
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
