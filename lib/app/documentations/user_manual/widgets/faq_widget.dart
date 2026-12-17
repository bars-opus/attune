// lib/features/documentation/presentation/widgets/faq_widget.dart
import 'dart:math' as math;

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/documentations/user_manual/widgets/drawer_section.dart';
import 'package:attune/core/utils/exports/export_screens.dart';

class FAQWidget extends StatefulWidget {
  final List<FAQModel> faqs;
  final bool groupByCategory;

  /// Sits inside a page that scrolls (the attachment result): the list
  /// takes its own height and doesn't scroll by itself.
  final bool shrinkWrap;

  const FAQWidget({
    super.key,
    required this.faqs,
    this.groupByCategory = true,
    this.shrinkWrap = false,
  });

  @override
  State<FAQWidget> createState() => _FAQWidgetState();
}

class _FAQWidgetState extends State<FAQWidget> {
  final Map<String, bool> _expandedStates = {};

  @override
  void initState() {
    super.initState();
    // Initialize all FAQs as collapsed
    for (final faq in widget.faqs) {
      _expandedStates[faq.id] = faq.isExpanded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final faqs = widget.faqs;

    if (widget.groupByCategory) {
      final categorized = _groupFAQsByCategory(faqs);
      return _buildCategorizedFAQs(context, categorized);
    }

    return _buildSimpleFAQs(context, faqs);
  }

  Map<String, List<FAQModel>> _groupFAQsByCategory(List<FAQModel> faqs) {
    final Map<String, List<FAQModel>> categorized = {};

    for (final faq in faqs) {
      categorized.putIfAbsent(faq.category, () => []).add(faq);
    }

    // Sort categories and FAQs within
    categorized.forEach((category, categoryFaqs) {
      categoryFaqs.sort((a, b) => a.order.compareTo(b.order));
    });

    return categorized;
  }

  Widget _buildCategorizedFAQs(
    BuildContext context,
    Map<String, List<FAQModel>> categorized,
  ) {
    final categories = categorized.keys.toList()..sort();
    final colorScheme = Theme.of(context).colorScheme;

    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, categoryIndex) {
        final category = categories[categoryIndex];
        final categoryFaqs = categorized[category]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Header
            Padding(
              padding: EdgeInsets.only(bottom: 16.h, top: 8.h),
              child: Text(
                category == 'General'
                    ? AppLocalizations.of(context)!.manual_faqCategoryGeneral
                    : category,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colorScheme.onBackground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // FAQs in this category
            for (final (i, faq) in categoryFaqs.indexed)
              _buildFAQItem(
                context,
                faq,
                isLast: i == categoryFaqs.length - 1,
              ),
            // Divider between categories (except last)
            if (categoryIndex < categories.length - 1) ...[
              Gap(Spacing.md),
              const AppDivider(),
              Gap(Spacing.md),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSimpleFAQs(BuildContext context, List<FAQModel> faqs) {
    return ListView.builder(
      shrinkWrap: widget.shrinkWrap,
      physics: widget.shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: widget.shrinkWrap ? EdgeInsets.zero : null,
      itemCount: faqs.length,
      itemBuilder: (context, index) {
        return _buildFAQItem(
          context,
          faqs[index],
          isLast: index == faqs.length - 1,
        );
      },
    );
  }

  /// One question: it opens like the manual's sections (owner 2026-11-28),
  /// the answer unrolling under it and the chevron turning.
  Widget _buildFAQItem(
    BuildContext context,
    FAQModel faq, {
    required bool isLast,
  }) {
    final isExpanded = _expandedStates[faq.id] ?? false;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: Column(
        children: [
          DrawerSection(
            key: ValueKey(faq.id),
            open: isExpanded,
            header: (progress) => _FaqHeader(
              question: faq.question,
              progress: progress,
              onTap: () => setState(() {
                _expandedStates[faq.id] = !isExpanded;
              }),
            ),
            rows: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Spacing.md.w,
                  Spacing.xs.h,
                  Spacing.md.w,
                  Spacing.md.h,
                ),
                child: Text(
                  faq.answer,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          // A line between questions, none after the last (owner
          // 2026-11-28): the category's own line, or nothing, follows.
          if (!isLast) AppDivider(),
        ],
      ),
    );
  }
}

/// A question as a drawer heading: the question in the app's green and the
/// manual's chevron, which turns with a small spring as the answer opens.
class _FaqHeader extends StatelessWidget {
  const _FaqHeader({
    required this.question,
    required this.progress,
    required this.onTap,
  });

  final String question;
  final Animation<double> progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final turn = CurvedAnimation(
      parent: progress,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
    return AnimatedBuilder(
      animation: progress,
      builder:
          (context, _) => Semantics(
            // Its own node, so the open answer is read on its own after it.
            container: true,
            button: true,
            expanded: progress.value > 0.5,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Spacing.md.w,
                  vertical: Spacing.smMd.h,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        question,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: Spacing.sm),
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
                ),
              ),
            ),
          ),
    );
  }
}
