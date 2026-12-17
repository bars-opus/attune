import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'dart:math' as math;

// lib/features/documentation/documentation_screen.dart
// import 'package:attune/core/utils/exports/export_screens.dart';

import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_groups.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/widgets/drawer_section.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Full-page version — pushed as its own route (has its own Scaffold/AppBar).
/// For embedding inside a bottom sheet (BottomSheetUtils.showDocumentationBottomSheet's
/// `widget:` param already supplies the Scaffold/ScaffoldMessenger wrapper),
/// use [DocumentationList] instead — a nested Scaffold inside the sheet's
/// constrained body renders blank rather than throwing a visible error.
class DocumentationScreen extends StatelessWidget {
  const DocumentationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CircleAppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        // Reading only: the round close on the left, as every sheet with
        // nothing to finish (owner 2026-12-07).
        leading: const CircleCloseButton(),
      ),
      // Room under the close (owner 2026-12-02).
      body: const Padding(
        padding: EdgeInsets.only(top: Spacing.md),
        child: DocumentationList(),
      ),
    );
  }
}

/// The guides, grouped into sections (owner 2026-11-26), with no
/// Scaffold/AppBar of its own — safe to embed directly inside a bottom sheet
/// or any other host (it needs a bounded height).
///
/// A search field at the top (titles, subtitles and the guides' own words),
/// then the sections, each with its guides. [initiallyOpen] picks the sections that start open (null:
/// none); a closed section shows its heading and count, and opens on a tap.
/// While searching, every section with a match is open.
class DocumentationList extends ConsumerStatefulWidget {
  const DocumentationList({super.key, this.initiallyOpen});

  /// The sections open at first; null: none, every section starts closed
  /// so the first look is only the headings (owner 2026-11-26).
  final Set<DocumentationGroup>? initiallyOpen;

  @override
  ConsumerState<DocumentationList> createState() => _DocumentationListState();
}

class _DocumentationListState extends ConsumerState<DocumentationList> {
  final _search = TextEditingController();
  late final Set<DocumentationGroup> _open = {
    ...(widget.initiallyOpen ?? const <DocumentationGroup>{}),
  };
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Everything a search looks through for [module], lower case.
  String _haystack(BuildContext context, DocumentationModule module) {
    final b = StringBuffer()
      ..write(module.getTitle(context))
      ..write(' ')
      ..write(module.getSubtitle(context));
    for (final section in module.getSections(context)) {
      b
        ..write(' ')
        ..write(section.title)
        ..write(' ')
        ..write(section.subtitle ?? '');
      for (final c in section.contents) {
        b
          ..write(' ')
          ..write(c.title)
          ..write(' ')
          ..write(c.content);
        for (final point in c.bulletPoints ?? const <String>[]) {
          b
            ..write(' ')
            ..write(point);
        }
      }
    }
    return b.toString().toLowerCase();
  }

  void _openModule(DocumentationModule module) {
    BottomSheetUtils.showDocumentationBottomSheet(
      context: context,
      showButtons: false,
      widget: DocumentationTabView(module: module, showDocumentationFirst: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    DocumentationRegistry.initialize();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Topics for switched-off features stay hidden.
    final modules = DocumentationRegistry.visibleModules(
      ref.watch(documentationFlagsProvider).valueOrNull ?? const {},
    );

    final terms = _query.toLowerCase().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final searching = terms.isNotEmpty;
    final shown = searching
        ? modules.where((m) {
            final text = _haystack(context, m);
            return terms.every(text.contains);
          }).toList()
        : modules;

    final byGroup = <DocumentationGroup, List<DocumentationModule>>{};
    for (final m in shown) {
      byGroup.putIfAbsent(documentationGroupFor(m.id), () => []).add(m);
    }
    final groups = [for (final g in DocumentationGroup.values) if (byGroup[g]?.isNotEmpty ?? false) g];

    // A tap anywhere outside the field puts the keyboard away (owner
    // 2026-11-26); taps still reach the rows.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The app's search field (owner 2026-11-28): the white pill on the
        // sheet's neutral background, as iOS's own search.
        // No side padding of its own (owner 2026-11-28): the pill spans the
        // same width as the sections below, and its search icon lines up
        // with their headings' text.
        Padding(
          padding: EdgeInsets.only(bottom: Spacing.sm),
          child: SearchFormField(
            controller: _search,
            hintText: AppLocalizations.of(context)!.manual_searchHint,
            onChanged: (v) => setState(() => _query = v),
            onClearPressed: () => setState(() => _query = ''),
          ),
        ),
        Expanded(
          child: groups.isEmpty
              ? Center(
                  child: Padding(
                    padding: Spacing.allLg,
                    child: Text(
                      AppLocalizations.of(context)!.manual_noMatch(_query),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                )
              // The platform's scrollbar while it scrolls (owner
              // 2026-12-17).
              : Scrollbar(
                child: ListView(
                  // No controller of its own: inside the guides sheet this
                  // takes the sheet's (PrimaryScrollController), which is
                  // what lets a pull down at the top dismiss the sheet.
                  primary: true,
                  padding: EdgeInsets.only(bottom: Spacing.xl),
                  children: [
                    for (var gi = 0; gi < groups.length; gi++) ...[
                      // A hairline between sections (owner 2026-11-26).
                      // None under an open section: its card already ends
                      // it (owner 2026-11-28).
                      if (gi > 0 && !(searching || _open.contains(groups[gi - 1])))
                        Padding(
                          // More room between sections (owner 2026-11-26).
                          padding: EdgeInsets.symmetric(vertical: Spacing.sm),
                          child: Divider(
                            height: 1,
                            thickness: 0.5,
                            indent: Spacing.md,
                            endIndent: Spacing.md,
                            color: scheme.outlineVariant,
                          ),
                        ),
                      DrawerSection(
                        key: ValueKey(groups[gi]),
                        open: searching || _open.contains(groups[gi]),
                        header: (progress) => _GroupHeader(
                          title: groups[gi].title(AppLocalizations.of(context)!),
                          count: byGroup[groups[gi]]!.length,
                          progress: progress,
                          onTap: searching
                              ? null
                              : () => setState(() {
                                    final g = groups[gi];
                                    _open.contains(g) ? _open.remove(g) : _open.add(g);
                                  }),
                        ),
                        // The section's guides in one white card, with
                        // Settings' corners (owner 2026-12-02); it unrolls
                        // under the heading as one piece.
                        rows: [
                          CardInkWell(
                            margin: EdgeInsets.zero,
                            elevation: 0.5,
                            borderRadius: BorderRadiusTokens.lgAll,
                            borderColor: Colors.transparent,
                            color: scheme.surface,
                            // Plain points, not screen-scaled, as the
                            // section headings' own padding.
                            padding: const EdgeInsets.symmetric(
                              horizontal: Spacing.md,
                              vertical: Spacing.smMd,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (i, module) in byGroup[groups[gi]]!.indexed)
                                  Padding(
                                    padding: EdgeInsets.symmetric(vertical: Spacing.xs.h),
                                    child: InfoRowWidget(
                                      title: module.getTitle(context),
                                      subtitle: module.getSubtitle(context),
                                      icon: module.icon,
                                      avatarRadius: 25.h,
                                      onTap: () => _openModule(module),
                                      showTrailingArrow: true,
                                      // A line between guides, none after the last.
                                      showDivider: i < byGroup[groups[gi]]!.length - 1,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
        ),
      ],
      ),
    );
  }
}

/// A section's heading: its name, how many guides (in a small pill that
/// fills in as the section opens) and a chevron that turns with a spring.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.title,
    required this.count,
    required this.progress,
    required this.onTap,
  });

  final String title;
  final int count;

  /// How open the section is, 0..1.
  final Animation<double> progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final turn = CurvedAnimation(parent: progress, curve: Curves.easeOutBack, reverseCurve: Curves.easeInCubic);
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final t = progress.value.clamp(0.0, 1.0);
        return Semantics(
          header: true,
          button: onTap != null,
          expanded: t > 0.5,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.lg, Spacing.md, Spacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  // A circle, not a pill (owner 2026-11-26): it grows with the
                  // text size and stays round.
                  Container(
                    constraints: BoxConstraints.tight(
                      Size.square(26 * MediaQuery.textScalerOf(context).scale(1)),
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Color.lerp(scheme.surfaceContainerHighest, scheme.primary, t * 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$count',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Color.lerp(scheme.onSurfaceVariant, scheme.onPrimary, t),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: Spacing.sm),
                    // Drawn, not a rotated Icon: it turns inside its own
                    // fixed box, so it can't drift out of the row while the
                    // section above resizes (owner 2026-11-26).
                    SizedBox.square(
                      dimension: 24,
                      child: CustomPaint(
                        painter: DrawerChevronPainter(
                          angle: math.pi * turn.value,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The guides in the app's sheet, every section closed (the intro's "Read
/// more", the terms' "User guides", owner 2026-11-28).
void showUserGuidesSheet(BuildContext context) {
  BottomSheetUtils.showDocumentationBottomSheet(
    context: context,
    showButtons: false,
    // The app's neutral background (the search field is the lighter
    // surface on it).
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    widget: const Padding(
      padding: EdgeInsets.only(top: 16),
      child: DocumentationList(),
    ),
  );
}
