import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/core/dictation/dictation_providers.dart';
import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/core/flags/public_app_config.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart';
import 'package:attune/features/auth/providers/auth_provider.dart';
import 'package:attune/features/conflict_toolkit/data/pause_service.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart';
import 'package:attune/features/opinions/presentation/providers/opinions_safety_provider.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/safety/self_check/safety_self_check_service.dart';
import 'package:attune/features/subscriptions/presentation/subscription_providers.dart';
import 'package:attune/features/wins/presentation/win_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The feature flags read once per process. Re-read on resume and on a
/// change of signed-in user, so a flag turned on or off reaches a running
/// app without a relaunch (sync audit, 2026-10-18). Riverpod keeps the
/// previous value while a re-read is in flight, so nothing flickers.
final List<ProviderOrFamily> refreshedFlagProviders = [
  quizClinicalSignoffProvider,
  coupleMapEnabledProvider,
  appreciationEnabledProvider,
  winsEnabledProvider,
  quietStatesEnabledProvider,
  safetySelfCheckEnabledProvider,
  conflictToolkitEnabledProvider,
  documentationFlagsProvider,
  publicAppConfigProvider,
  flowFlagsProvider,
  // Spec 1 W9b.
  opinionsSafetyReadProvider,
  // Dictation (plan 2026-12-03).
  dictationEnabledProvider,
  // Journal onboarding (plan 2026-12-03).
  journalOnboardingEnabledProvider,
  // Subscriptions phase 3: a plan bought, renewed or lapsed elsewhere.
  subscriptionStateProvider,
];

class FeatureFlagRefresher extends ConsumerStatefulWidget {
  const FeatureFlagRefresher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<FeatureFlagRefresher> createState() =>
      _FeatureFlagRefresherState();
}

class _FeatureFlagRefresherState extends ConsumerState<FeatureFlagRefresher> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() {
    if (!mounted) return;
    for (final provider in refreshedFlagProviders) {
      ref.invalidate(provider);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Spec 1 W9b: read from the start, so the first post or comment menu
    // (which reads it once, when it opens) already knows.
    ref.listen(opinionsSafetyReadProvider, (_, __) {});
    // Dictation: warm, so the first field already knows (no mic popping in).
    ref.listen(dictationEnabledProvider, (_, __) {});
    // Journal onboarding (final review I-1): warm, so the first surface
    // (the chat card, a journal) already knows, and a failed first read is
    // tried again on resume rather than first met by the couples journal.
    ref.listen(journalOnboardingEnabledProvider, (_, __) {});
    // Subscriptions phase 3: warm, so a lock that cannot wait (the AI
    // session opener) and the Plus marks already know the plan.
    ref.listen(subscriptionStateProvider, (_, __) {});
    ref.listen(currentUserProvider.select((u) => u?.id), (previous, next) {
      if (previous != next) _refresh();
    });
    return widget.child;
  }
}
