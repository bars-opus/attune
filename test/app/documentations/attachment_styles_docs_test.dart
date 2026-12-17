// Owner 2026-12-17: the attachment deep dive is a manual guide, so it has
// FAQs and can be found again in the manual. Every factual line traces to
// docs/superpowers/research/2026-12-17-attachment-education/sources.md;
// the approved text is
// docs/superpowers/specs/2026-12-17-attachment-deep-dive-copy.md.
import 'package:attune/app/documentations/user_manual/data/attachment_style_quiz_docs.dart';
import 'package:attune/app/documentations/user_manual/data/attachment_styles_docs.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_groups.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late BuildContext ctx;

  Future<void> grab(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String allText() {
    final docs = AttachmentStylesDocs();
    return [
      docs.getTitle(ctx),
      docs.getSubtitle(ctx),
      for (final s in docs.getSections(ctx)) ...[
        s.title,
        for (final c in s.contents) ...[c.title, c.content, ...?c.bulletPoints],
      ],
      for (final f in docs.getFAQs(ctx)) ...[f.question, f.answer],
    ].join('\n');
  }

  testWidgets('a guide in Understanding yourselves, listed in the manual', (
    tester,
  ) async {
    await grab(tester);
    final docs = AttachmentStylesDocs();
    expect(docs.id, attachmentStylesDocsId);
    expect(docs.getTitle(ctx), 'Attachment styles, a deep dive');
    expect(documentationGroupOf[docs.id], DocumentationGroup.understanding);
    DocumentationRegistry.initialize();
    expect(
      DocumentationRegistry.getAllModules().map((m) => m.id),
      contains(attachmentStylesDocsId),
    );
  });

  testWidgets('it covers what attachment is, the styles, change, the '
      'pairings and the cautions', (tester) async {
    await grab(tester);
    final titles = [
      for (final s in AttachmentStylesDocs().getSections(ctx)) s.title,
    ];
    expect(titles, const [
      'What attachment is',
      'What your quiz measures',
      'The four styles',
      'How common each style is',
      'Your style can change',
      'When two styles meet',
      'What attachment style is not',
      'Sources',
    ]);
    final heads = [
      for (final s in AttachmentStylesDocs().getSections(ctx))
        for (final c in s.contents) c.title,
    ];
    for (final h in const [
      'Secure',
      'Anxious (also called preoccupied)',
      'Avoidant (also called dismissive)',
      'Fearful-avoidant',
      'Secure with secure',
      'Secure with anxious',
      'Secure with avoidant',
      'Anxious with avoidant',
      'Anxious with anxious',
      'Avoidant with avoidant',
      'The pursue-and-withdraw cycle',
    ]) {
      expect(heads, contains(h), reason: h);
    }
    final all = allText();
    expect(all, contains('Bowlby, J. (1988)'));
    expect(all, contains('Fraley, R. C., Hudson'));
  });

  testWidgets('"help is here" opens the Safety guide', (tester) async {
    await grab(tester);
    final links = [
      for (final s in AttachmentStylesDocs().getSections(ctx))
        for (final c in s.contents)
          if (c.type == ManualContentType.link) c,
    ];
    expect(links, hasLength(1));
    expect(links.single.linkedModuleId, 'safety');
    expect(links.single.content, contains('help is here'));
  });

  testWidgets('the FAQs answer what people ask, from the sources', (
    tester,
  ) async {
    await grab(tester);
    final faqs = AttachmentStylesDocs().getFAQs(ctx);
    expect(faqs.map((f) => f.question), const [
      'Why does my result say "leaning"?',
      'Is one style better than the others?',
      'Can I have a different style with different people?',
      'Does my style mean my relationship will fail?',
      'Did my childhood decide my style?',
      'Can a partner change my style?',
      'Is fearful-avoidant the same as "disorganised"?',
      "Can attachment explain a partner's controlling behaviour?",
      'Is my attachment style a diagnosis?',
    ]);
    final orders = faqs.map((f) => f.order).toList();
    expect(orders.toSet().length, orders.length, reason: 'unique order');
    final control =
        faqs.firstWhere((f) => f.question.contains('controlling')).answer;
    expect(control, startsWith('No.'));
    expect(control, contains('Safety'));
  });

  testWidgets('it never says what the research does not support', (
    tester,
  ) async {
    await grab(tester);
    final all = allText().toLowerCase();
    // Hyphenated personal styles are not recognised styles.
    for (final s in const [
      'secure-avoidant',
      'anxious-secure',
      'cautiously secure',
    ]) {
      expect(all, isNot(contains(s)), reason: s);
    }
    // No unsourced statistic, no gender rule, no "fixed for life".
    expect(all, isNot(contains('80%')));
    expect(all, isNot(contains('women demand')));
    expect(all, isNot(contains('fixed for life')));
    // The one survey figure comes with its limits.
    expect(all, contains('59% were secure, 25% avoidant and 11% anxious'));
    expect(all, contains('the numbers shift'));
    // Pairings with little research say so.
    expect(RegExp('rather than a finding').allMatches(all).length, 2);
    // Examples are marked as examples.
    expect(RegExp(r'\*\*for example:\*\*').allMatches(all).length, 9);
  });

  testWidgets('the quiz guide tells the truth about sharing and retakes and '
      'points to the deep dive', (tester) async {
    await grab(tester);
    final quiz = AttachmentStyleQuizDocs();
    final text = [
      for (final s in quiz.getSections(ctx))
        for (final c in s.contents) c.content,
      for (final f in quiz.getFAQs(ctx)) f.answer,
    ].join('\n');
    // An attachment result can't be shared, and a retake replaces it.
    expect(text, isNot(contains('choose to share')));
    expect(text, isNot(contains('past results are kept')));
    expect(text, contains("can't be shared"));
    expect(text, contains('replaces the old one'));
    final links = [
      for (final s in quiz.getSections(ctx))
        for (final c in s.contents)
          if (c.type == ManualContentType.link) c.linkedModuleId,
    ];
    expect(links, contains(attachmentStylesDocsId));
  });
}
