import 'dart:async';

import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:clock/clock.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/motion/settle_in.dart';
import 'package:attune/features/auth/intro/widgets/intro_guide_widget.dart';
import 'package:attune/features/couple_profile/data/about_us_chat_card_store.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/presentation/about_us_entry.dart';
import 'package:attune/features/couple_profile/presentation/about_us_missing.dart';
import 'package:attune/features/couple_profile/presentation/couple_profile_providers.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show coupleProfileEnabledProvider;
import 'package:attune/home/home_seams.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Journal onboarding Spec 1 (plan
// docs/superpowers/plans/2026-12-03-journal-onboarding.md): the empty
// couple chat offers "About us" first, before the manual-topic cards. A
// gentle card, never a gate: messaging is never blocked. The chat only
// asks whether to show it (aboutUsChatCardQuestionsProvider) and only for
// a linked couple (a chat that can send); About us's model stays inside
// this feature.

/// "Not now" for one account and one relationship on this phone.
class AboutUsChatCardHidden
    extends AutoDisposeFamilyNotifier<bool, (String, String)> {
  AboutUsChatCardStore? _store() {
    try {
      return AboutUsChatCardStore(
        ref.read(sharedPreferencesProvider),
        userId: arg.$1,
      );
    } catch (_) {
      return null; // no stored settings (a bare test host): nothing kept
    }
  }

  @override
  bool build((String, String) arg) => _store()?.hiddenFor(arg.$2) ?? false;

  Future<void> hide() async {
    state = true;
    await _store()?.hide(arg.$2);
  }
}

/// Keyed by (account id, relationship id).
final aboutUsChatCardHiddenProvider = NotifierProvider.autoDispose
    .family<AboutUsChatCardHidden, bool, (String, String)>(
      AboutUsChatCardHidden.new,
    );

/// The longest the empty chat holds its card row for About us (first
/// open of a run, nothing remembered). Past it the topic cards show
/// without the About us card, and nothing is put before them later in
/// that open, so the row never jumps.
const aboutUsChatCardHoldBound = Duration(seconds: 2);

/// The last answer per (account, relationship) in this run, so a later
/// open of the empty chat draws its row at once while About us is read
/// again. In memory only (core question names, no answers); cleared on
/// sign-out with the card's "Not now" (device_wipes.dart).
class AboutUsChatCardMemory {
  AboutUsChatCardMemory._();

  static final _last = <(String, String), List<AboutUsQuestion>>{};

  static Future<void> clear() async => _last.clear();
}

/// The core questions the empty chat's card asks for the couple
/// [relationshipId] (empty: no card), or null while that isn't known yet:
/// the chat then holds its card row, so the About us card and the topic
/// cards appear together and nothing shifts.
///
/// Empty unless journal_onboarding and About us are on, someone is signed
/// in, this account hasn't said "Not now" for this couple on this phone,
/// and a core question is unanswered by either partner (a partner's answer
/// arriving, the together signal, shortens or hides it). Known-empty, never
/// held, when About us can't be read (offline). Null while the flag is
/// read for the first time, About us loads, or the couple's name loads
/// (so the subtitle never swaps); at most [aboutUsChatCardHoldBound] in one
/// open, then known-empty for the rest of it. A later open in this run
/// answers at once with the last answer while the fresh read follows. The
/// caller asks only for a linked couple.
class AboutUsChatCardQuestions
    extends AutoDisposeFamilyNotifier<List<AboutUsQuestion>?, String> {
  DateTime? _since;
  Timer? _timer;

  /// Held past the bound: no card for the rest of this open.
  bool _gaveUp = false;

  /// Answered once in this open (from memory or a read): never held again.
  bool _answered = false;

  @override
  List<AboutUsQuestion>? build(String relationshipId) {
    ref.onDispose(() => _timer?.cancel());
    final userId = ref.watch(homeAuthProvider).currentUser?.id;
    final key = userId == null ? null : (userId, relationshipId);
    final answer = _read(userId, relationshipId);
    if (answer != null) {
      if (key != null) AboutUsChatCardMemory._last[key] = answer;
      _answered = true;
      return _gaveUp ? const [] : answer;
    }
    if (_gaveUp) return const [];
    if (key != null) {
      final last = AboutUsChatCardMemory._last[key];
      if (last != null) {
        _answered = true;
        return last;
      }
    }
    if (_answered) return state ?? const [];
    final since = _since ??= clock.now();
    final left = aboutUsChatCardHoldBound - clock.now().difference(since);
    if (left <= Duration.zero) {
      _gaveUp = true;
      return const [];
    }
    _timer = Timer(left, () {
      _gaveUp = true;
      ref.invalidateSelf();
    });
    return null;
  }

  /// The answer from what is known now, or null while something it needs
  /// is still being read.
  List<AboutUsQuestion>? _read(String? userId, String relationshipId) {
    final flag = ref.watch(journalOnboardingEnabledProvider);
    if (!flag.hasValue) return flag.isLoading ? null : const [];
    if (flag.value != true) return const [];
    if (!ref.watch(coupleProfileEnabledProvider)) return const [];
    if (userId == null) return const [];
    // Another account signing in rebuilds this (homeAuth's user changes
    // the profile, which is watched below): its own "Not now" is asked.
    if (ref.watch(aboutUsChatCardHiddenProvider((userId, relationshipId)))) {
      return const [];
    }
    final profile = ref.watch(
      coupleProfileProvider(AboutUsTarget.shared(relationshipId)),
    );
    if (!profile.hasValue) return profile.isLoading ? null : const [];
    final missing = aboutUsMissing(profile.value, core: aboutUsCoreQuestions);
    if (missing.isEmpty) return const [];
    // The subtitle names the couple: wait for the name so it never swaps.
    // A name that can't be read is no name.
    final name = ref.watch(coupleNameProvider(relationshipId));
    if (!name.hasValue && name.isLoading) return null;
    return missing;
  }
}

final aboutUsChatCardQuestionsProvider = NotifierProvider.autoDispose
    .family<AboutUsChatCardQuestions, List<AboutUsQuestion>?, String>(
      AboutUsChatCardQuestions.new,
    );

/// The card itself, the same size and look as the manual-topic cards
/// beside it ([GuideCard]). Tapping it asks only the missing core
/// questions; the close button ("Not now") hides it for this account on
/// this phone. Draws nothing once there is nothing to ask.
class AboutUsChatCard extends ConsumerStatefulWidget {
  const AboutUsChatCard({
    super.key,
    required this.relationshipId,
    this.size = 250,
  });

  final String relationshipId;

  /// The card's square side, as the row's other cards.
  final double size;

  @override
  ConsumerState<AboutUsChatCard> createState() => _AboutUsChatCardState();
}

/// How long "Not now" takes to ease the card shut (owner 2026-12-04).
const aboutUsChatCardLeaveDuration = Duration(milliseconds: 280);

class _AboutUsChatCardState extends ConsumerState<AboutUsChatCard>
    with SingleTickerProviderStateMixin {
  // 1 = open; "Not now" runs it to 0, then hides (the row closes up).
  late final AnimationController _open;
  late final Animation<double> _eased;

  @override
  void initState() {
    super.initState();
    _open = AnimationController(
      vsync: this,
      duration: aboutUsChatCardLeaveDuration,
      value: 1,
    );
    _eased = CurvedAnimation(parent: _open, curve: Curves.easeInOutCubic);
  }

  bool _leaving = false;

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  Future<void> _notNow(AppLocalizations loc) async {
    if (_leaving) return;
    final userId = ref.read(homeAuthProvider).currentUser?.id;
    if (userId == null) return;
    final hidden = ref.read(
      aboutUsChatCardHiddenProvider((userId, widget.relationshipId)).notifier,
    );
    _leaving = true;
    SemanticsService.announce(
      loc.aboutUs_chatCardHidden,
      Directionality.of(context),
    );
    // Reduce motion: it simply goes.
    if (!MediaQuery.disableAnimationsOf(context)) {
      await _open.reverse().orCancel.catchError((_) {});
    }
    hidden.hide();
  }

  @override
  Widget build(BuildContext context) {
    final questions = ref.watch(
      aboutUsChatCardQuestionsProvider(widget.relationshipId),
    );
    if (questions == null || questions.isEmpty) {
      return const SizedBox.shrink();
    }
    final loc = AppLocalizations.of(context)!;
    final couple =
        ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull;
    final card = GuideCard(
      icon: Icons.favorite_border_rounded,
      title: loc.aboutUs_cardTitle,
      subtitle:
          couple == null
              ? loc.aboutUs_chatCardBodyUnnamed
              : loc.aboutUs_chatCardBody(couple),
      size: widget.size,
      onTap: () {
        if (_leaving) return;
        openAboutUsQuestions(
          context,
          AboutUsTarget.shared(widget.relationshipId),
          questions,
        );
      },
      dismissLabel: loc.flow_notNow,
      onDismiss: () => _notNow(loc),
    );
    // Arrives with a settle (once); leaves by easing shut sideways, so the
    // topic cards beside it slide over rather than jump.
    return SettleIn(
      child: SizeTransition(
        sizeFactor: _eased,
        axis: Axis.horizontal,
        axisAlignment: -1,
        child: FadeTransition(opacity: _eased, child: card),
      ),
    );
  }
}
