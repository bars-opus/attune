// Journal onboarding Spec 2 (plan
// docs/superpowers/plans/2026-12-03-journal-onboarding.md): what About us
// tells the couples journal's setup. About us's model is read only inside
// this feature (test/architecture/couple_profile_never_typed_test.dart), so
// the setup gets plain answers from here: which core questions are still
// missing (screen 1), the one question to ask on screen 2, and the few
// life events that order screen 3's picks. Nothing here is a type or a
// score: they are the couple's own answers, as they gave them.
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/domain/couple_profile.dart';
import 'package:attune/features/couple_profile/presentation/about_us_missing.dart';
import 'package:attune/features/couple_profile/presentation/couple_profile_providers.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show coupleProfileEnabledProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The setup's screen 2: one question, chosen from About us in this order
/// (the plan's Spec 2): engaged -> the wedding date; else long distance ->
/// the next visit; else living together -> the bills; else married -> the
/// anniversary (About us's own question, while unanswered); else dating ->
/// date ideas; else nothing (screen 2 is skipped).
enum AboutUsSetupAsk {
  weddingDate,
  nextVisit,
  bills,
  anniversary,
  dateIdeas,
  nothing,
}

/// What the setup needs from About us, read once per screen.
@immutable
class AboutUsSetupFacts {
  const AboutUsSetupFacts({
    this.known = false,
    this.missing = const [],
    this.ask = AboutUsSetupAsk.nothing,
    this.engaged = false,
    this.expecting = false,
    this.longDistance = false,
  });

  /// Nothing known (About us off, or it couldn't be read): screens 1 and 2
  /// are skipped and screen 3 keeps its own order.
  static const unknown = AboutUsSetupFacts();

  /// About us was read.
  final bool known;

  /// The core questions neither partner has answered (screen 1), in order.
  final List<AboutUsQuestion> missing;

  final AboutUsSetupAsk ask;

  /// Life events that put a pick first on screen 3 (stage engaged,
  /// children expecting, living long distance).
  final bool engaged;
  final bool expecting;
  final bool longDistance;

  @override
  bool operator ==(Object other) =>
      other is AboutUsSetupFacts &&
      other.known == known &&
      listEquals(other.missing, missing) &&
      other.ask == ask &&
      other.engaged == engaged &&
      other.expecting == expecting &&
      other.longDistance == longDistance;

  @override
  int get hashCode => Object.hash(
    known,
    Object.hashAll(missing),
    ask,
    engaged,
    expecting,
    longDistance,
  );

  @override
  String toString() =>
      'AboutUsSetupFacts(known: $known, missing: $missing, ask: $ask, '
      'engaged: $engaged, expecting: $expecting, longDistance: $longDistance)';
}

/// The setup's facts from [profile] (null: nothing known).
AboutUsSetupFacts aboutUsSetupFacts(CoupleProfile? profile) {
  if (profile == null) return AboutUsSetupFacts.unknown;
  final stage = profile.stage;
  final living = profile.living;
  final ask =
      stage == CoupleStage.engaged
          ? AboutUsSetupAsk.weddingDate
          : living == Living.longDistance
          ? AboutUsSetupAsk.nextVisit
          : living == Living.together
          ? AboutUsSetupAsk.bills
          : stage == CoupleStage.married
          // About us's own question; never asked twice (Spec 1 "ask once").
          ? (profile.readOnly ||
                  aboutUsAnswered(profile, AboutUsQuestion.anniversary)
              ? AboutUsSetupAsk.nothing
              : AboutUsSetupAsk.anniversary)
          : stage == CoupleStage.dating
          ? AboutUsSetupAsk.dateIdeas
          : AboutUsSetupAsk.nothing;
  return AboutUsSetupFacts(
    known: true,
    missing: aboutUsMissing(profile, core: aboutUsCoreQuestions),
    ask: ask,
    engaged: stage == CoupleStage.engaged,
    expecting: profile.children == Children.expecting,
    longDistance: living == Living.longDistance,
  );
}

/// The couple [relationshipId]'s setup facts: loading while About us is
/// read; [AboutUsSetupFacts.unknown] with About us off; an error when it
/// can't be read (the setup then asks nothing About us would answer).
/// Follows answers as they are saved (screen 1 changes screen 2).
final aboutUsSetupFactsProvider = Provider.autoDispose
    .family<AsyncValue<AboutUsSetupFacts>, String>((ref, relationshipId) {
      if (!ref.watch(coupleProfileEnabledProvider)) {
        return const AsyncData(AboutUsSetupFacts.unknown);
      }
      return ref
          .watch(coupleProfileProvider(AboutUsTarget.shared(relationshipId)))
          .whenData(aboutUsSetupFacts);
    });

/// Sends what this phone still owes About us for the couple
/// [relationshipId] (answers queued offline, this account's draft ones
/// first, as a save sends them) before the journal's setup seeds from the
/// server's About us (review I1: starters are add-only, so an answer still
/// on this phone would never shape them). True: nothing is owed now (all
/// sent, nothing queued, or About us off, when nothing is sent, as the
/// app's own replay). False: something is still on this phone.
final aboutUsSetupSendOwedProvider =
    Provider<Future<bool> Function(String relationshipId)>(
      (ref) => (relationshipId) async {
        if (!ref.read(coupleProfileEnabledProvider)) return true;
        final outbox = ref.read(aboutUsOutboxProvider)();
        if (outbox == null) return true;
        final service = ref.read(coupleProfileServiceProvider);
        final linked = ref.read(aboutUsLinkedRelationshipIdProvider);
        for (final target in [
          const AboutUsTarget.draft(),
          AboutUsTarget.shared(relationshipId),
        ]) {
          if (outbox.pending(target) == null) continue;
          await outbox.flushTarget(
            service,
            target,
            linkedRelationshipId: linked,
          );
          if (outbox.pending(target) != null) return false;
        }
        return true;
      },
    );

/// About us's questions inside the setup: [questions] as the first-time
/// flow asks them (Spec 1's subset flow), with the setup's own ways out
/// ([exits]: "Not now" and "Skip setup" under Skip, back on the first
/// question, and what a Skip setup on its way or failed shows). [onDone]
/// when it finishes.
class AboutUsSetupQuestions extends StatelessWidget {
  const AboutUsSetupQuestions({
    super.key,
    required this.relationshipId,
    required this.questions,
    required this.onDone,
    required this.exits,
  });

  final String relationshipId;
  final List<AboutUsQuestion> questions;
  final VoidCallback onDone;
  final AboutUsFlowExits exits;

  @override
  Widget build(BuildContext context) => AboutUsQuestionFlow(
    target: AboutUsTarget.shared(relationshipId),
    questions: questions,
    onDone: onDone,
    exits: exits,
  );
}
