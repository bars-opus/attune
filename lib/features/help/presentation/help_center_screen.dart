import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/widgets/faq_widget.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/constants.dart';
import 'package:attune/core/utils/url_launcher_utils.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/dismiss_keyboard_on_tap.dart';
import 'package:attune/core/widgets/feedback/empty_state.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/help/data/help_topics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Opens an email to support. Says which version and kind of phone, and
/// nothing else about the person.
Future<void> contactSupport(BuildContext context, {String? topic}) =>
    UrlLauncherUtils.launchEmail(
      context: context,
      email: AppConstants.supportEmail,
      // i18n-ignore: the subject of an email to the support team, who read English.
      subject: topic == null ? 'Help with Attune' : 'Help with Attune: $topic',
      body:
          '\n\n\nAttune ${AppConstants.appVersion}, ${defaultTargetPlatform.name}',
    );

/// Settings -> Help (owner 2026-12-01): search, then the topics people get
/// stuck on, then a person. Open signed out too: not being able to sign in
/// is one of them.
class HelpCenterScreen extends ConsumerStatefulWidget {
  const HelpCenterScreen({super.key});

  static const routeName = '/settings/help';

  @override
  ConsumerState<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends ConsumerState<HelpCenterScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Guides for switched-off features stay out; unread is off.
    final flags =
        ref.watch(documentationFlagsProvider).valueOrNull ?? const <String>{};
    final topics = [
      for (final topic in helpTopicsOf(AppLocalizations.of(context)!))
        if (topic.faqs(context, flags) case final faqs when faqs.isNotEmpty)
          (topic, faqs),
    ];
    final terms = [
      for (final t in _query.toLowerCase().split(RegExp(r'\s+')))
        if (t.isNotEmpty) t,
    ];
    return Scaffold(
      appBar: CircleAppBar(title: Text(AppLocalizations.of(context)!.help_title)),
      body: DismissKeyboardOnTap(
        child: SafeArea(
          child: AppContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.md,
                    Spacing.sm,
                    Spacing.md,
                    Spacing.md,
                  ),
                  child: SearchFormField(
                    controller: _search,
                    hintText: AppLocalizations.of(context)!.help_search,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                Expanded(
                  child:
                      terms.isEmpty
                          ? _Topics(topics: topics)
                          : _Results(
                            key: ValueKey(terms.join(' ')),
                            faqs: _matches(topics, terms),
                          ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The answers holding every word, those with it in the question first.
  List<FAQModel> _matches(
    List<(HelpTopic, List<FAQModel>)> topics,
    List<String> terms,
  ) {
    final inQuestion = <FAQModel>[];
    final inAnswer = <FAQModel>[];
    final seen = <String>{};
    for (final (_, faqs) in topics) {
      for (final faq in faqs) {
        if (!seen.add(faq.id)) continue;
        final question = faq.question.toLowerCase();
        if (terms.every(question.contains)) {
          inQuestion.add(faq);
        } else if (terms.every(
          '$question ${faq.answer.toLowerCase()}'.contains,
        )) {
          inAnswer.add(faq);
        }
      }
    }
    return [...inQuestion, ...inAnswer];
  }
}

class _Topics extends StatelessWidget {
  const _Topics({required this.topics});

  final List<(HelpTopic, List<FAQModel>)> topics;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.xl),
    children: [
      CardInkWell(
        margin: EdgeInsets.zero,
        enableFeedback: false,
        // Settings' groups' height (owner 2026-12-02).
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.lg,
        ),
        child: Column(
          children: [
            for (final (i, (topic, faqs)) in topics.indexed)
              InfoRowWidget(
                title: topic.title,
                subtitle: topic.subtitle,
                icon: topic.icon,
                showAvatar: false,
                showTrailingArrow: true,
                showDivider: i < topics.length - 1,
                onTap:
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => HelpTopicScreen(topic: topic, faqs: faqs),
                      ),
                    ),
              ),
          ],
        ),
      ),
      const SizedBox(height: Spacing.md),
      const ContactSupportCard(),
    ],
  );
}

class _Results extends StatelessWidget {
  const _Results({super.key, required this.faqs});

  final List<FAQModel> faqs;

  @override
  Widget build(BuildContext context) =>
      faqs.isEmpty
          ? ListView(
            padding: const EdgeInsets.all(Spacing.md),
            children: [
              EmptyStateWidget(
                type: EmptyStateType.custom,
                icon: Icons.search_off_outlined,
                title: AppLocalizations.of(context)!.help_noAnswers,
                subtitle: AppLocalizations.of(context)!.help_noAnswersBody,
              ),
              ContactSupportCard(),
            ],
          )
          : _Answers(faqs: faqs);
}

/// One topic's questions, each opening its answer.
class HelpTopicScreen extends StatelessWidget {
  const HelpTopicScreen({super.key, required this.topic, required this.faqs});

  final HelpTopic topic;
  final List<FAQModel> faqs;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CircleAppBar(title: Text(topic.title)),
    body: SafeArea(
      child: AppContentWidth(child: _Answers(faqs: faqs, topic: topic.title)),
    ),
  );
}

class _Answers extends StatelessWidget {
  const _Answers({required this.faqs, this.topic});

  final List<FAQModel> faqs;
  final String? topic;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Padding(
          // A topic's page: room under the bar (owner 2026-12-02). Search
          // results sit under the search field, which has its own.
          padding: EdgeInsets.fromLTRB(
            Spacing.md,
            topic != null ? Spacing.lg : 0,
            Spacing.md,
            0,
          ),
          child: CardInkWell(
            margin: EdgeInsets.zero,
            enableFeedback: false,
            // Settings' groups' height (owner 2026-12-02).
            padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
            child: FAQWidget(faqs: faqs, groupByCategory: false),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: ContactSupportCard(topic: topic),
      ),
    ],
  );
}

/// "Still need help?": a person, by email.
class ContactSupportCard extends StatelessWidget {
  const ContactSupportCard({super.key, this.topic});

  final String? topic;

  @override
  Widget build(BuildContext context) => CardInkWell(
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.md,
      vertical: Spacing.sm,
    ),
    onTap: () => contactSupport(context, topic: topic),
    child: InfoRowWidget(
      title: AppLocalizations.of(context)!.help_stillNeed,
      subtitle: AppLocalizations.of(context)!.help_emailUs,
      icon: Icons.mail_outline_rounded,
      showAvatar: false,
      showTrailingArrow: true,
      showDivider: false,
    ),
  );
}
