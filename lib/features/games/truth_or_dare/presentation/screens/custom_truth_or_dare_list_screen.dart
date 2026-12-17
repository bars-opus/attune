// lib/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_list_screen.dart

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/custom_truth_or_dare_card.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CustomTruthOrDareListScreen extends ConsumerStatefulWidget {
  const CustomTruthOrDareListScreen({super.key});

  @override
  ConsumerState<CustomTruthOrDareListScreen> createState() =>
      _CustomTruthOrDareListScreenState();
}

class _CustomTruthOrDareListScreenState
    extends ConsumerState<CustomTruthOrDareListScreen> {
  @override
  void initState() {
    super.initState();
    // Both decks are kept for the app run: read again each time this opens,
    // so prompts written or shared since show, and a read that failed is
    // asked again. Through the container: the screen's own ref cannot be
    // used before initState has finished.
    final container = ProviderScope.containerOf(context, listen: false);
    container.invalidate(myCustomTruthOrDareQuestionsProvider);
    container.invalidate(partnerCustomTruthOrDareQuestionsProvider);
  }

  Future<void> _openCreate() async {
    final needsRefresh = await context.pushNamed('customTruthOrDareCreate');
    if (needsRefresh == true) {
      ref.invalidate(myCustomTruthOrDareQuestionsProvider);
      ref.invalidate(partnerCustomTruthOrDareQuestionsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final customQuestionsAsync = ref.watch(
      myCustomTruthOrDareQuestionsProvider,
    );
    // "Your partner" when the name is not known, never "Partner".
    final l = AppLocalizations.of(context)!;
    final partnerName = GameText.partnerLabel(
      l,
      ref.watch(partnerNameProvider).valueOrNull,
      sentenceStart: true,
    );

    return DefaultTabController(
      length: 2,
      child: TruthOrDareScaffold(
        title: l.games_truthOrDare_yourPrompts,
        bottom: TruthOrDarePrimaryAction(
          label: l.games_truthOrDare_writeQuestion,
          icon: Icons.add_rounded,
          onPressed: _openCreate,
        ),
        child: Column(
          children: [
            Container(
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: palette.panel,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.line),
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: palette.ink,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: palette.canvas,
                unselectedLabelColor: palette.mutedInk,
                // From the theme, so the labels keep its font: a bare style
                // here would replace it.
                labelStyle: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                unselectedLabelStyle: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                tabs: [
                  Tab(text: l.games_truthOrDare_mine),
                  Tab(
                    child: Text(
                      partnerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: TabBarView(
                children: [
                  // My questions tab
                  _PromptDeck(
                    questions: customQuestionsAsync,
                    emptyIcon: Icons.edit_note_outlined,
                    emptyTitle: l.games_truthOrDare_noCustom,
                    emptyMessage: l.games_truthOrDare_noCustomBody,
                    itemBuilder:
                        (question) => CustomTruthOrDareCard(
                          question: question,
                          isOwnQuestion: true,
                          onDeleted: () {
                            ref.invalidate(
                              myCustomTruthOrDareQuestionsProvider,
                            );
                          },
                          onPrivacyChanged: () {
                            ref.invalidate(
                              myCustomTruthOrDareQuestionsProvider,
                            );
                            ref.invalidate(
                              partnerCustomTruthOrDareQuestionsProvider,
                            );
                          },
                          onSharedChanged: () {
                            // For future community sharing
                          },
                        ),
                  ),
                  // Partner's questions tab
                  _PromptDeck(
                    questions: ref.watch(
                      partnerCustomTruthOrDareQuestionsProvider,
                    ),
                    emptyIcon: Icons.person_outline,
                    emptyTitle: l.games_truthOrDare_noShared,
                    emptyMessage: l.games_truthOrDare_noSharedBody(partnerName),
                    itemBuilder:
                        (question) => CustomTruthOrDareCard(
                          question: question,
                          isOwnQuestion: false,
                          onReported: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l.games_truthOrDare_reportThanks),
                              ),
                            );
                            ref.invalidate(
                              partnerCustomTruthOrDareQuestionsProvider,
                            );
                          },
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One tab's prompts, or why there are none.
class _PromptDeck extends StatelessWidget {
  const _PromptDeck({
    required this.questions,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.itemBuilder,
  });

  final AsyncValue<List<CustomTruthOrDareQuestion>> questions;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final Widget Function(CustomTruthOrDareQuestion question) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return questions.when(
      loading:
          () => Center(
            // Holds still under reduced motion, unlike a spinner.
            child: TruthOrDareWaitingMark(
              color: TruthOrDarePalette.of(context).ink,
            ),
          ),
      error:
          (_, __) => _DeckMessage(
            icon: Icons.cloud_off_rounded,
            title:
                AppLocalizations.of(context)!.games_truthOrDare_wentWrongGoBack,
          ),
      data: (items) {
        if (items.isEmpty) {
          return _DeckMessage(
            icon: emptyIcon,
            title: emptyTitle,
            message: emptyMessage,
          );
        }
        return ListView.separated(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 12),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, index) => itemBuilder(items[index]),
        );
      },
    );
  }
}

class _DeckMessage extends StatelessWidget {
  const _DeckMessage({required this.icon, required this.title, this.message});

  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: palette.panel,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: palette.ink),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.ink,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
