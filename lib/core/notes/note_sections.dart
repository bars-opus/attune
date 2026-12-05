import 'package:attune/core/notes/note_section.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// One titled group of keyed rows for [NoteSectionsSliver].
typedef NoteSectionRows = ({String title, List<Widget> rows});

/// A notes-style list's sections (Pinned, Today, Yesterday…) as a lazy
/// sliver: only the sections on screen are built, and each animates its
/// own rows (NoteSection.animated). A section that empties (its last row
/// deleted or pinned away) is kept, closing, until its close is done, and
/// then dropped; one that turns up later (the first pin) grows open. Under
/// an AnimatedKeyedTravel, a row moving between built sections glides.
///
/// Laziness is per section: a section's rows are built together, as before.
class NoteSectionsSliver extends StatefulWidget {
  const NoteSectionsSliver({super.key, required this.sections});

  final List<NoteSectionRows> sections;

  @override
  State<NoteSectionsSliver> createState() => _NoteSectionsSliverState();
}

class _NoteSectionsSliverState extends State<NoteSectionsSliver> {
  /// What is shown: the sections given, plus those still closing.
  late List<NoteSectionRows> _shown = widget.sections;
  final Set<String> _closing = {};
  final Set<String> _appearing = {};

  @override
  void didUpdateWidget(NoteSectionsSliver oldWidget) {
    super.didUpdateWidget(oldWidget);
    final given = widget.sections;
    final titles = {for (final s in given) s.title};
    final before = {for (final s in _shown) s.title};
    final next = [...given];
    for (var i = 0; i < _shown.length; i++) {
      final s = _shown[i];
      if (titles.contains(s.title)) continue;
      // Emptied: kept where it was, given no rows, so it closes.
      _closing.add(s.title);
      final shownTitles = {for (final n in next) n.title};
      final after = _shown
          .take(i)
          .toList()
          .reversed
          .where((p) => shownTitles.contains(p.title));
      final at =
          after.isEmpty
              ? 0
              : next.indexWhere((n) => n.title == after.first.title) + 1;
      next.insert(at, (title: s.title, rows: const <Widget>[]));
    }
    _closing.removeAll(titles); // back again (Undo)
    for (final t in titles) {
      if (!before.contains(t)) _appearing.add(t);
    }
    if (_appearing.isNotEmpty) {
      // Only a section built now grows in; one first built on a later
      // scroll is simply there.
      SchedulerBinding.instance.addPostFrameCallback((_) => _appearing.clear());
    }
    _shown = next;
  }

  void _closed(String title) {
    if (!mounted || !_closing.contains(title)) return;
    setState(() {
      _closing.remove(title);
      _shown = [
        for (final s in _shown)
          if (s.title != title) s,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildListDelegate([
        for (final s in _shown)
          NoteSection(
            key: ValueKey('section-${s.title}'),
            title: s.title,
            animated: true,
            appear: _appearing.contains(s.title),
            onClosed:
                _closing.contains(s.title) ? () => _closed(s.title) : null,
            children: s.rows,
          ),
      ]),
    );
  }
}
