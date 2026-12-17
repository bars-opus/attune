// Spec 2 §3.2 D1, as the shared feature intro (owner 2026-12-16; was an
// 8-item list). A closed country is §3.10 instead, its own unanimated page.
import 'package:attune/app/documentations/user_manual/data/dating_mode_docs.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/intro/presentation/screens/feature_intro_flow_screen.dart';
import 'package:attune/features/dating/data/dating_home.dart';
import 'package:attune/features/dating/data/dating_names.dart';
import 'package:attune/features/dating/data/dating_providers.dart';
import 'package:attune/features/dating/routes/dating_routes.dart';
import 'package:attune/features/dating/routes/dating_setup_steps.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DatingHowStep extends ConsumerStatefulWidget {
  const DatingHowStep({super.key, required this.nav});

  final DatingStepNav nav;

  @override
  ConsumerState<DatingHowStep> createState() => _DatingHowStepState();
}

class _DatingHowStepState extends ConsumerState<DatingHowStep> {
  bool _closedSent = false;

  /// M-6: a closed country is §3.10's own page (never animated, §3.0).
  void _notOpen(DatingHome home) {
    if (_closedSent) return;
    _closedSent = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.go(
        DatingPaths.notOpenFor(
          country: home.country,
          region:
              home.state == DatingHomeState.regionClosed ? home.region : null,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final home =
        ref
            .watch(datingHomeProvider(ref.watch(datingAccountProvider)))
            .valueOrNull;
    if (home != null &&
        const {
          DatingHomeState.featureUnavailable,
          DatingHomeState.countryClosed,
          DatingHomeState.regionClosed,
        }.contains(home.state)) {
      _notOpen(home);
      return const Scaffold(body: SizedBox.shrink());
    }
    final open = ref.watch(datingAvailabilityProvider).valueOrNull;
    final first = home?.firstDropAt?.toLocal();
    // The brief carries what changes by place and time; the rest of the
    // old list (chats kept apart, photos and questions) is in Docs.
    final brief = [
      loc.dating_how1,
      loc.dating_how2,
      loc.dating_how4,
      if (first != null) loc.dating_how6(MyDateFormat.toDate(first)),
      if (open != null && open.countries.isNotEmpty)
        loc.dating_how7(datingOpenList(loc, open)),
      loc.dating_how8,
    ].join(' ');
    // Owner 2026-12-16: the shared feature intro (as the journals'), not a
    // numbered list. Close is "Set up later"; "Not ready?" stays on Me's
    // Dating section, where Set up Dating is tapped.
    return FeatureIntroFlowScreen(
      module: DatingModeDocs(),
      briefParagraph: brief,
      launchLabel: loc.flow_slotSetUp,
      onClose: widget.nav.toMe,
      onComplete: () => widget.nav.next('looking-for'),
    );
  }
}
