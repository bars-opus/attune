// lib/features/documentation/presentation/widgets/documentation_tab_view.dart
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/widgets/faq_widget.dart';
import 'package:attune/app/documentations/user_manual/widgets/manual_widget.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DocumentationTabView extends ConsumerStatefulWidget {
  final DocumentationModule module;
  final bool showDocumentationFirst;

  const DocumentationTabView({
    super.key,
    required this.module,
    this.showDocumentationFirst = true,
    this.relatedDepth = 0,
  });

  /// 0: opened by itself; 1: a related topic opened over it. Keeps the
  /// stack to two sheets (owner 2026-11-28).
  final int relatedDepth;

  @override
  ConsumerState<DocumentationTabView> createState() =>
      _DocumentationTabViewState();
}

class _DocumentationTabViewState extends ConsumerState<DocumentationTabView> {
  DocumentationModule get _currentModule => widget.module;

  /// How far past the top of a tab's list it has been pulled down, in
  /// points, during the current drag.
  double _pull = 0;
  bool _closing = false;

  /// A pull this far down past the top of any tab closes the sheet.
  static const double _closePull = 72;

  /// Pull-down to close (owner 2026-11-28). Each tab scrolls on its own, so
  /// a pull at the top stops in that list and never reaches the sheet's own
  /// drag; it is caught here instead: past the top by [_closePull], the
  /// sheet closes. iOS lists bounce (they report pixels below 0), Android
  /// lists stop at the edge (they report overscroll): both count. Only a
  /// finger's drag counts, never a fling settling.
  bool _onScroll(ScrollNotification n) {
    if (_closing || n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollStartNotification) {
      _pull = 0;
    } else if (n is ScrollUpdateNotification && n.dragDetails != null) {
      if (n.metrics.pixels < n.metrics.minScrollExtent) {
        _pull = n.metrics.minScrollExtent - n.metrics.pixels;
      }
    } else if (n is OverscrollNotification &&
        n.dragDetails != null &&
        n.overscroll < 0) {
      _pull += -n.overscroll;
    } else if (n is ScrollEndNotification) {
      _pull = 0;
    }
    if (_pull >= _closePull && ModalRoute.of(context) is PopupRoute) {
      _closing = true;
      Navigator.of(context).maybePop();
    }
    return false;
  }

  /// A related topic (its card, or a link in the text) opens in a sheet of
  /// its own, with its full Guide and FAQs, over this one, so swiping it
  /// down comes back here (owner 2026-11-28). Two sheets at most: a related
  /// topic opened from a related sheet takes that sheet's place, so
  /// swiping down always returns to the topic you started from.
  void _openRelated(DocumentationModule related) {
    final navigator = Navigator.of(context);
    // The navigator outlives this sheet: the new one opens from there.
    final host = navigator.context;
    final replace =
        widget.relatedDepth >= 1 && ModalRoute.of(context) is PopupRoute;
    if (replace) navigator.pop();
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: host,
      showButtons: false,
      widget: DocumentationTabView(
        module: related,
        showDocumentationFirst: widget.showDocumentationFirst,
        relatedDepth: replace ? widget.relatedDepth : widget.relatedDepth + 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final relatedIds = DocumentationRegistry.getRelatedModuleIds(
      _currentModule.id,
    );
    // Related topics for switched-off features are left out.
    final enabled = ref.watch(documentationFlagsProvider).valueOrNull ?? const {};
    final relatedModules =
        relatedIds
            .map((id) => DocumentationRegistry.getById(id))
            .whereType<DocumentationModule>()
            .where(
              (m) => DocumentationRegistry.requiredFlags(m.id).every(enabled.contains),
            )
            .toList();

    final tabs = [
      AppTabItem(
        // "Guide", not "Documentation" (owner 2026-11-28): a plain word,
        // the one the manual uses ("Search the guides").
        label: AppLocalizations.of(context)!.manual_tabGuide,
        icon: Icons.article,
        // Links in the text open the same related topics the tab lists.
        // The platform's scrollbar while it scrolls (owner 2026-12-17).
        content: Scrollbar(
          child: ManualWidget(
            sections: _currentModule.getSections(context),
            linkTargets: {for (final m in relatedModules) m.id: m},
            onOpenLink: _openRelated,
          ),
        ),
      ),
      AppTabItem(
        label: AppLocalizations.of(context)!.manual_tabFaqs,
        icon: Icons.help_outline,
        content: Scrollbar(
          child: FAQWidget(faqs: _currentModule.getFAQs(context)),
        ),
      ),
      if (relatedModules.isNotEmpty)
        AppTabItem(
          label: AppLocalizations.of(context)!.manual_tabRelated,
          icon: Icons.apps_outlined,
          content: Scrollbar(
            child: _RelatedModulesList(
              modules: relatedModules,
              onTap: _openRelated,
            ),
          ),
        ),
    ];

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Column(
      children: [
        Expanded(
          child: TabsWithContent(
            key: ValueKey(_currentModule.id),
            useNestedScrollMode: true,
            tabs: widget.showDocumentationFirst ? tabs : tabs.reversed.toList(),
            initialIndex: 0,
            scrollable: false,
            showContent: true,
          ),
        ),
      ],
    ),
    );
  }
}

class _RelatedModulesList extends StatelessWidget {
  const _RelatedModulesList({required this.modules, required this.onTap});

  final List<DocumentationModule> modules;
  final ValueChanged<DocumentationModule> onTap;

  @override
  Widget build(BuildContext context) {
    // final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      children:
          modules.map((module) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: Spacing.xs.h),
              child: InfoRowWidget(
                title: module.getTitle(context),
                subtitle: module.getSubtitle(context),
                icon: module.icon,

                // trailing: Icon(
                //   Icons.chevron_right_rounded,
                //   size: IconSizes.md.h,
                //   color: colorScheme.onBackground.withValues(alpha: 0.3),
                // ),
                avatarRadius: 25.h,
                onTap: () => onTap(module),
                showTrailingArrow: true,
              ),
            );
          }).toList(),
    );
  }
}
