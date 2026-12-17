// Spec 2 W3a (§3.1, §3.15; carries 1, 3, 8, 9, 13): the Dating section in
// Me, driven by get_dating_home() alone. Every state the server names has
// its card; any other reads as unavailable (Task 1's model). A 200 ms
// cross-fade between states (none with reduce motion); one semantic region
// "Dating"; a failed or offline read says so (nothing is cached). Nothing
// here is kept on the phone (D20; Spec 2 W8b: but a same-gender trip's
// note answer, trip_phone.dart, R-T4-9); taps belong to the account that
// made them (D8). Spec 2 W8b (§2.3, §3.11): the device check and the away
// card. Fix round 1 (I-2, I-3): a trip on Me is one neutral line and "What
// this means"; the note's words, the place and the choices are only on
// /dating/away (Me has no FLAG_SECURE or capture cover).
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/app/documentations/user_manual/data/dating_mode_docs.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/line_with_read_more.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/utils/constants.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart'
    show FlowErrorLine;
import 'package:attune/features/dating/data/dating_home.dart';
import 'package:attune/features/dating/data/dating_home_repository.dart';
import 'package:attune/features/dating/data/dating_names.dart';
import 'package:attune/features/dating/data/dating_providers.dart';
import 'package:attune/features/dating/data/dating_rpc.dart';
import 'package:attune/features/dating/device/dating_device_check.dart';
import 'package:attune/features/dating/device/dating_trip.dart';
import 'package:attune/features/dating/device/dating_surface.dart';
import 'package:attune/features/dating/gentle_wait/gentle_wait_providers.dart'
    show datingOnlineProvider;
import 'package:attune/features/dating/report/restricted_screen.dart'
    show datingSupportContactProvider, datingSupportMail;
import 'package:attune/features/dating/routes/dating_routes.dart';
import 'package:attune/features/dating/routes/dating_setup_steps.dart'
    show datingStepLocation;
import 'package:attune/features/dating/section/dating_faces_art.dart';
import 'package:attune/features/dating/section/dating_why_sheet.dart';
import 'package:attune/features/dating/setup/dating_list_names.dart';
import 'package:attune/features/dating/verify/dating_reverify_line.dart';
import 'package:attune/features/me/presentation/path_switch.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/features/onboarding/presentation/path_chooser.dart'
    show PathChoiceOutcome;
import 'package:attune/features/onboarding/presentation/providers/home_state_providers.dart';
import 'package:attune/home/home_seams.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DatingSection extends ConsumerStatefulWidget {
  const DatingSection({super.key});

  @override
  ConsumerState<DatingSection> createState() => _DatingSectionState();
}

class _DatingSectionState extends ConsumerState<DatingSection>
    with WidgetsBindingObserver {
  final _keys = DatingActionKeys();
  bool _busy = false;
  DatingLifecycleError? _error;
  DatingNoticeResult? _notice;

  /// Final client fix (M-4): the account whose email app didn't open from
  /// Contact support here (said in the app's own words, with the address).
  String? _noMailFor;

  /// Spec 2 W8b: the signed-in account's home, followed for the check.
  ProviderSubscription<AsyncValue<DatingHome>>? _homeWatch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual<String?>(datingAccountProvider, (previous, next) {
      if (previous == next || !mounted) return;
      // Spec 2 W8b (D8): the next account's home is followed for itself.
      _watchHome(next);
      setState(() {
        _busy = false;
        _error = null;
        _notice = null;
        _noMailFor = null;
      });
    });
    // Final client fix (I-1): Dating's device checker lives while the
    // section shows (its answers, its throttle, its lifecycle hook).
    ref.listenManual(datingDeviceCheckerProvider, (_, __) {});
    // Spec 2 W8b (§2.3): each good home read may check where the phone is.
    _watchHome(ref.read(datingAccountProvider));
  }

  void _watchHome(String? account) {
    _homeWatch?.close();
    _homeWatch = ref.listenManual<AsyncValue<DatingHome>>(
      datingHomeProvider(account),
      (_, next) {
        if (next.isLoading || next.hasError) return;
        _maybeCheck(account, next.valueOrNull);
      },
      fireImmediately: true,
    );
  }

  /// Spec 2 W8b (§2.3, §2.5): someone with Dating data, on a phone Dating
  /// can use, checks where they are at most once per 15 minutes while the
  /// section shows; when the answer disagrees with the home shown (a trip
  /// began or ended), the home is read again once. A failed check changes
  /// nothing. Final client fix (I-1): the check is Dating's checker's (it
  /// also starts on resume, on the first Dating page and from Dating's
  /// reads); a home read while one is under way waits for its answer; an
  /// answer that changed what the phone knew has read the home again
  /// already.
  Future<void> _maybeCheck(String? account, DatingHome? home) async {
    if (account == null || home == null) return;
    final run = ref
        .read(datingDeviceCheckerProvider.notifier)
        .ensure(account, home: home);
    if (run == null) return;
    final done = await run;
    if (!mounted || ref.read(datingAccountProvider) != account) return;
    if (done.answer.ok && !done.changed && done.answer.disagreesWith(home)) {
      _refresh();
    }
  }

  /// M-4 (W4b carry): support's email, as the restricted screen opens it;
  /// no email app is said here, never the shared util's English snackbar.
  Future<void> _contactSupport() async {
    final account = ref.read(datingAccountProvider);
    try {
      await ref.read(datingSupportContactProvider)(
        context,
        datingSupportMail(),
      );
    } catch (_) {
      if (!mounted || ref.read(datingAccountProvider) != account) return;
      setState(() => _noMailFor = account);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() =>
      ref.invalidate(datingHomeProvider(ref.read(datingAccountProvider)));

  Future<void> _resume() async {
    if (_busy) return;
    final account = ref.read(datingAccountProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref
        .read(datingLifecycleGatewayProvider)
        .resume(_keys.keyFor('resume', account));
    // Carry A (T1 I-1): a final answer drops the key, so the next Resume
    // is a new request; busy or failed keeps it for the retry.
    _keys.settle('resume', error: result.error);
    if (!mounted || ref.read(datingAccountProvider) != account) return;
    final error = result.error;
    setState(() {
      _busy = false;
      // Already resumed elsewhere: just read the home again.
      _error = error == DatingLifecycleError.notPaused ? null : error;
    });
    if (result.ok || error == DatingLifecycleError.notPaused) _refresh();
  }

  Future<void> _tellMe(String country, String? region) async {
    if (_busy) return;
    final account = ref.read(datingAccountProvider);
    setState(() {
      _busy = true;
      _notice = null;
    });
    final result = await ref
        .read(datingHomeGatewayProvider)
        .requestNotice(country, region: region);
    if (!mounted || ref.read(datingAccountProvider) != account) return;
    setState(() {
      _busy = false;
      _notice = result;
    });
    // Fix round 1 (Minor 1): a saved request changes the home too (the
    // notice and has_data, so the settings link), as already_open does.
    if (result == DatingNoticeResult.saved ||
        result == DatingNoticeResult.alreadyOpen) {
      _refresh();
    }
  }

  /// Spec 1's one-tap "Not ready?" (as the slot had it).
  Future<void> _notReady() async {
    final userId = ref.read(homeAuthProvider).currentUser?.id;
    if (userId == null) return;
    final shown = ref.read(homeStateProvider(userId));
    final outcome = await switchPath(
      context,
      ref,
      to: AppPath.justMe,
      oneTap: true,
      home: shown,
    );
    if (outcome == PathChoiceOutcome.relationshipOpen && mounted) {
      await showSharedSpaceSheetAfterRefusal(context, shown);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final account = ref.watch(datingAccountProvider);
    final home = ref.watch(datingHomeProvider(account));
    final online = ref.watch(datingOnlineProvider).valueOrNull ?? true;
    // One entry per account (D8), so a value here is this account's; a
    // failed refresh never shows the last state (nothing is cached).
    final data = home.hasError ? null : home.valueOrNull;
    // Spec 2 W8b (§3.11): the place of a trip, held while the section shows
    // (watched from the first frame, so a check's answer is never lost), for
    // /dating/away opened from here. Fix round 1 (I-2): never shown on Me.
    ref.watch(datingTripPlaceProvider(account));
    final Object key;
    final Widget child;
    if (data != null) {
      key = data.state;
      child = _card(context, loc, data, online);
    } else if (home.hasError) {
      key = 'error';
      child = _SectionCard(
        title: loc.flow_slotDatingTitle,
        children: [
          if (!online)
            _Calm(loc.dating_offline)
          else
            FlowErrorLine(text: loc.dating_errorGeneric, liveRegion: true),
          FlowSecondaryButton(
            label: loc.dating_retry,
            busy: home.isLoading,
            onPressed: _refresh,
          ),
          // T12 fix 1 (M-3): while the home can't be read, Leave and Clear
          // stay one tap away (settings offers both on an unread home).
          FlowTextLink(
            label: loc.dating_settingsTitle,
            alignment: AlignmentDirectional.centerStart,
            onPressed: () => context.push(DatingPaths.settings),
          ),
        ],
      );
    } else {
      key = 'loading';
      child = const SizedBox(height: 96);
    }
    // Spec 2 W8a fix round 1 (M-3): nothing of the section under quick
    // exit's decoy (it keeps its place, so Me doesn't move).
    return DatingSurfaceGuard.section(
      child: Semantics(
        container: true,
        label: loc.flow_slotDatingTitle,
        // A new account gets a new switcher (D8, I-8): the last account's
        // card never stays in the tree while it would fade out.
        child: KeyedSubtree(
          key: ValueKey(account),
          child: AnimatedSwitcher(
            duration:
                reduceMotionOf(context)
                    // Fix round 1 (Minor 4): reduce motion fades at 150 ms.
                    ? kReducedMotionFade
                    : const Duration(milliseconds: 200),
            child: KeyedSubtree(key: ValueKey(key), child: child),
          ),
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    AppLocalizations loc,
    DatingHome h,
    bool online,
  ) {
    final country = h.country;
    // C-2: whenever there is Dating data to leave or clear, in every state,
    // Dating settings (and with it Leave and Clear) is one tap away.
    final settings =
        h.hasData || h.hasProfile || h.notice.requested
            ? FlowTextLink(
              label: loc.dating_settingsTitle,
              alignment: AlignmentDirectional.centerStart,
              onPressed: () => context.push(DatingPaths.settings),
            )
            : null;
    final notReady = FlowTextLink(
      label: loc.flow_slotNotReady,
      alignment: AlignmentDirectional.centerStart,
      onPressed: _notReady,
    );
    // Spec 2 W8b fix round 1 (I-2, I-3): while a same-gender trip lasts,
    // the active and gentle-wait cards say one neutral line and link to
    // /dating/away, where the note and "Keep it hidden" always are (the way
    // back after "Show it on this phone anyway").
    final sameGender = h.trip?.kind == DatingTripKind.sameGender;
    final tripLink = FlowTextLink(
      key: const ValueKey('dating_trip_more'),
      label: loc.dating_tripMore,
      alignment: AlignmentDirectional.centerStart,
      onPressed: () => context.push(DatingPaths.away),
    );
    switch (h.state) {
      case DatingHomeState.featureUnavailable:
      case DatingHomeState.countryClosed:
        return _SectionCard(
          title:
              country == null
                  ? loc.flow_slotClosedTitle
                  : loc.dating_sectionNotOpen(datingCountryName(loc, country)),
          onTap: () => context.push(DatingPaths.notOpenFor(country: country)),
          children: [
            ..._notice_(loc, h, online, loc.dating_tellMe, null),
            notReady,
            if (settings != null) settings,
          ],
        );
      case DatingHomeState.regionClosed:
        final c = country ?? '';
        return _SectionCard(
          title: loc.dating_sectionRegionOpenOnly(
            datingRegionList(loc, c, h.openRegions),
          ),
          onTap:
              () => context.push(
                DatingPaths.notOpenFor(country: country, region: h.region),
              ),
          children: [
            ..._notice_(
              loc,
              h,
              online,
              loc.dating_tellMeRegion(datingRegionName(loc, c, h.region ?? '')),
              h.region,
            ),
            notReady,
            if (settings != null) settings,
          ],
        );
      case DatingHomeState.gentleWait:
        final opens = h.opensAt;
        return _SectionCard(
          title:
              opens == null
                  ? loc.flow_slotGentleWaitNoDate
                  : loc.flow_slotGentleWait(
                    MyDateFormat.toDate(opens.toLocal()),
                  ),
          onTap: () => context.push(DatingPaths.step('wait')),
          children: [
            FlowTextLink(
              label: loc.dating_gentleWaitTitle,
              alignment: AlignmentDirectional.centerStart,
              onPressed: () => context.push(DatingPaths.step('wait')),
            ),
            if (settings != null) settings,
          ],
        );
      case DatingHomeState.notStarted:
        return _SectionCard(
          centered: true,
          // In one card again (owner 2026-12-16).
          // Taller than the other states' cards (owner 2026-12-15).
          vertical: Spacing.xl,
          // Three drawn faces over the heading (owner 2026-12-15).
          art: const DatingFacesArt(),
          title: loc.flow_slotReadyToDate,
          lead: LineWithReadMore(
            line: loc.flow_slotDatingHow,
            ownLine: true,
            textAlign: TextAlign.center,
            onReadMore: () => BottomSheetUtils.showDocumentationBottomSheet<
              void
            >(
              context: context,
              showButtons: false,
              widget: DocumentationTabView(module: DatingModeDocs()),
            ),
          ),
          children: [
            FlowPrimaryButton(
              label: loc.flow_slotSetUp,
              onPressed: () => context.push(DatingPaths.step('how')),
            ),
            // The twin of the button above, without its outline (owner
            // 2026-12-17; outlined since 2026-12-15).
            FlowSecondaryButton(
              label: loc.flow_slotNotReady,
              outlined: false,
              textStyle: Theme.of(context).textTheme.labelLarge,
              onPressed: _notReady,
            ),
            // Room under "Not ready?" (owner 2026-12-16).
            const SizedBox(height: Spacing.lg),
            if (settings != null) settings,
          ],
        );
      case DatingHomeState.setupInProgress:
        return _SectionCard(
          title: loc.flow_slotDatingTitle,
          children: [
            FlowSecondaryButton(
              label: loc.dating_sectionFinish,
              onPressed:
                  () => context.push(DatingPaths.step(h.nextStep ?? 'how')),
            ),
            if (settings != null) settings,
          ],
        );
      case DatingHomeState.coolOff:
        final at = h.firstDropAt?.toLocal();
        return _SectionCard(
          title: loc.flow_slotDatingTitle,
          lines: [
            if (at != null)
              loc.dating_sectionFirstDrop(
                MyDateFormat.toDate(at),
                MyDateFormat.toTime(at),
              ),
            if (sameGender) loc.dating_tripSameGenderTitle,
          ],
          children: [
            if (sameGender) tripLink,
            if (settings != null) settings,
          ],
        );
      case DatingHomeState.active:
        return _SectionCard(
          title: loc.flow_slotDatingTitle,
          lines: [
            // Spec 2 W7a (§3.7): for 7 days after an accepted appeal.
            if (h.appealAccepted) loc.dating_appealAccepted,
            loc.dating_sectionActive,
            if (sameGender) loc.dating_tripSameGenderTitle,
          ],
          children: [
            // Spec 2 W5b (§3.1, §3.4): the day's introductions.
            FlowPrimaryButton(
              label: loc.dating_sectionOpenToday,
              onPressed: () => context.push(DatingPaths.today),
            ),
            // Spec 2 W6a (§3.1): then Conversations (the card spaces it;
            // final client fix C-1: no second gap).
            FlowSecondaryButton(
              label: loc.dating_chatsTitle,
              onPressed: () => context.push(DatingPaths.chats),
            ),
            if (sameGender) tripLink,
            if (settings != null) settings,
          ],
        );
      case DatingHomeState.paused:
        return _paused(context, loc, h, online, settings, tripLink);
      // Spec 2 W8b (§3.1, §3.11): hidden while away; shown on this phone
      // anyway, the conversations stay one tap away.
      case DatingHomeState.away:
        return _SectionCard(
          title: loc.flow_slotDatingTitle,
          lines: [loc.dating_sectionAway],
          onTap: () => context.push(DatingPaths.away),
          children: [
            tripLink,
            if (h.trip?.showHere ?? false)
              FlowSecondaryButton(
                label: loc.dating_chatsTitle,
                onPressed: () => context.push(DatingPaths.chats),
              ),
            if (settings != null) settings,
          ],
        );
      // Spec 2 W4b (§3.3.4): the re-check, or the setup again, here; a
      // phone with no install id can't be checked (T6 I-4 ruling).
      case DatingHomeState.reverifyDevice:
        final ready = datingDeviceReady(ref);
        if (ready == false) {
          return _plain(loc, loc.dating_deviceUnavailable, settings);
        }
        final restart = h.reverifyVariant == DatingReverifyVariant.setupRestart;
        return _SectionCard(
          title: loc.flow_slotDatingTitle,
          lines: [
            restart ? loc.dating_reverifyRestart : loc.dating_sectionReverify,
          ],
          onTap: ready == true ? () => context.push(DatingPaths.verify) : null,
          children: [
            if (ready == true)
              FlowSecondaryButton(
                label: restart ? loc.dating_startAgain : loc.dating_verifyTitle,
                onPressed: () => context.push(DatingPaths.verify),
              ),
            if (settings != null) settings,
          ],
        );
      // Spec 2 W4a (§3.1): the waiting screen of the check (§3.3 status).
      // Task 4 fix round 1 (M-7): 'verifying' is a person's review of two
      // photos or an ID check (a video result never waits), so the line
      // names no video.
      case DatingHomeState.verifying:
        return _SectionCard(
          title: loc.flow_slotDatingTitle,
          lines: [loc.dating_sectionVerifyingNeutral],
          onTap: () => context.push(DatingPaths.step('verify')),
          children: [
            FlowTextLink(
              label: loc.dating_verifyStatusLink,
              alignment: AlignmentDirectional.centerStart,
              onPressed: () => context.push(DatingPaths.step('verify')),
            ),
            if (settings != null) settings,
          ],
        );
      // Spec 2 W7a (§3.7): each leads to the screen with its category.
      case DatingHomeState.restricted:
        return _restricted(
          context,
          loc,
          loc.dating_sectionRestricted,
          settings,
        );
      case DatingHomeState.hold:
        return _restricted(
          context,
          loc,
          loc.dating_sectionHold,
          settings,
          // Fix round 1 (K-2, R-53): a hold leaves the chats open.
          chats: true,
        );
      case DatingHomeState.ageReview:
        return _restricted(
          context,
          loc,
          loc.dating_sectionAgeReview,
          settings,
        );
      case DatingHomeState.unavailable:
        return _plain(loc, loc.dating_sectionUnavailable, settings);
    }
  }

  Widget _restricted(
    BuildContext context,
    AppLocalizations loc,
    String line,
    Widget? settings, {
    bool chats = false,
  }) => _SectionCard(
    title: loc.flow_slotDatingTitle,
    lines: [line],
    children: [
      FlowSecondaryButton(
        key: const ValueKey('dating_section_restricted'),
        label: loc.dating_restrictedSeeWhy,
        onPressed: () => context.push(DatingPaths.restricted),
      ),
      if (chats)
        FlowSecondaryButton(
          key: const ValueKey('dating_section_hold_chats'),
          label: loc.dating_chatsTitle,
          onPressed: () => context.push(DatingPaths.chats),
        ),
      if (settings != null) settings,
    ],
  );

  Widget _plain(AppLocalizations loc, String line, Widget? settings) =>
      _SectionCard(
        title: loc.flow_slotDatingTitle,
        lines: [line],
        children: [if (settings != null) settings],
      );

  List<Widget> _notice_(
    AppLocalizations loc,
    DatingHome h,
    bool online,
    String label,
    String? region,
  ) {
    final country = h.country;
    return [
      if (h.notice.requested || _notice == DatingNoticeResult.saved)
        _Calm(loc.dating_tellMeDone)
      else if (h.notice.available && country != null)
        FlowSecondaryButton(
          label: label,
          busy: _busy,
          onPressed: online ? () => _tellMe(country, region) : null,
        ),
      if (_notice == DatingNoticeResult.busy) _Calm(loc.dating_busy),
      // Carry B (R-45, T3 M-5): the cap and the adult check, calmly.
      if (_notice == DatingNoticeResult.rateLimited)
        _Calm(loc.dating_errorRateLimited),
      if (_notice == DatingNoticeResult.notEligible)
        _Calm(loc.dating_noticeNotEligible),
      if (_notice == DatingNoticeResult.failed ||
          _notice == DatingNoticeResult.invalid)
        FlowErrorLine(text: loc.dating_errorGeneric, liveRegion: true),
    ];
  }

  Widget _paused(
    BuildContext context,
    AppLocalizations loc,
    DatingHome h,
    bool online,
    Widget? settings,
    Widget tripLink,
  ) {
    final reason = h.pauseReason;
    // Every reason has a safe card (carry 9); Resume only where resume can
    // work (the shared space, a parked number or travel keep it paused):
    // DatingHome.resumeOffered, the rule Dating settings uses too (T12 B).
    // Fix round 1 (I-2): the server says whether a shared space holds the
    // pause now. While one does, nothing resumes; a relationship pause
    // read after the space ended is a plain pause that can resume.
    final spaceOpen =
        reason == DatingPauseReason.relationship && h.canResume != true;
    final canResume = h.resumeOffered;
    // Spec 2 W4a (carry 1): a verification pause needs the check while the
    // server says nothing can resume it. Spec 2 W4b (Task 3 M-4): the
    // home's check says where it stands; anything else is a plain pause.
    final check =
        reason == DatingPauseReason.verification && h.canResume != true
            ? h.check
            : DatingPauseCheck.unknown;
    final needsCheck = check == DatingPauseCheck.needed;
    final line = switch (reason) {
      DatingPauseReason.relationship =>
        spaceOpen
            ? loc.dating_sectionPausedRelationship
            : loc.dating_sectionPaused,
      DatingPauseReason.sameGenderSwitch => loc.dating_sectionSameGenderNote(
        datingCountryName(loc, h.country ?? ''),
      ),
      DatingPauseReason.away => loc.dating_sectionAway,
      // Spec 2 W4a (carry 1): paused until the check passes again.
      DatingPauseReason.verification => switch (check) {
        DatingPauseCheck.needed => loc.dating_sectionPausedVerification,
        // Spec 2 W4b: a person or the ID vendor is checking.
        DatingPauseCheck.waiting => loc.dating_sectionVerifyingNeutral,
        // Spec 2 W4b (R-13): a failed ID check is final: support copy.
        DatingPauseCheck.ended => loc.dating_verifyAgeNotConfirmed,
        // Spec 2 W4b: the check holds; an open shared space keeps it.
        DatingPauseCheck.held => loc.dating_sectionPausedRelationship,
        DatingPauseCheck.unknown => loc.dating_sectionPaused,
      },
      _ => loc.dating_sectionPaused,
    };
    final ended = check == DatingPauseCheck.ended;
    return _SectionCard(
      title: loc.flow_slotDatingTitle,
      lines: [
        // Spec 2 W7a (§3.7): an accepted appeal leaves Dating paused
        // (R-53); fix round 1 (M-6): said without "open again".
        if (h.appealAccepted) loc.dating_appealAcceptedPaused,
        if (!ended) line,
        // Final client fix round 2 (server M-1; R-T7-14 extended): the home
        // names a trip while paused too. Me says the same neutral line as
        // the active and gentle-wait cards (the away one once: a travel
        // pause already says it) and links to /dating/away; the note's
        // words, the place and the choices stay there.
        if (h.trip?.kind == DatingTripKind.sameGender)
          loc.dating_tripSameGenderTitle,
        if (h.trip?.kind == DatingTripKind.away &&
            reason != DatingPauseReason.away)
          loc.dating_sectionAway,
      ],
      children: [
        // Final fix (M-10): the one final ending is D11's error row (the
        // icon, then the support copy at full contrast).
        if (ended)
          FlowErrorLine(
            text: line,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        if (reason == DatingPauseReason.sameGenderSwitch) ...[
          FlowTextLink(
            label: loc.dating_why,
            alignment: AlignmentDirectional.centerStart,
            onPressed:
                () => showDatingWhySheet(context, country: h.country ?? ''),
          ),
          FlowSecondaryButton(
            label: loc.dating_chooseAgain,
            // Final fix (M-8): D5 then D6, then back here (read again).
            onPressed:
                () => context.push(datingStepLocation('you?from=section')!),
          ),
        ],
        // Spec 2 W4a (carry 1): the way back is the check, not Resume.
        // Final fix (M-2): D11 from here comes back here (read again,
        // so Resume shows), never on through D12 and D13.
        if (needsCheck)
          FlowPrimaryButton(
            label: loc.dating_verifyTitle,
            onPressed:
                () => context.push(datingStepLocation('verify?from=section')!),
          ),
        // Spec 2 W4b (Task 3 M-4): where a waiting check is; a failed ID
        // check offers support only, nothing to try again.
        if (check == DatingPauseCheck.waiting)
          FlowTextLink(
            label: loc.dating_verifyStatusLink,
            alignment: AlignmentDirectional.centerStart,
            onPressed:
                () => context.push(datingStepLocation('verify?from=section')!),
          ),
        if (check == DatingPauseCheck.ended) ...[
          FlowTextLink(
            key: const ValueKey('dating_section_contact'),
            label: loc.flow_holdContact,
            alignment: AlignmentDirectional.centerStart,
            onPressed: _contactSupport,
          ),
          if (_noMailFor != null &&
              _noMailFor == ref.watch(datingAccountProvider))
            Semantics(
              liveRegion: true,
              child: SelectableText(
                loc.dating_restrictedNoMail(AppConstants.supportEmail),
                key: const ValueKey('dating_section_no_mail'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
        ],
        if (canResume)
          FlowPrimaryButton(
            label: loc.dating_resume,
            busy: _busy,
            onPressed: online ? _resume : null,
          ),
        if (_error != null) ..._errorRows(context, loc, _error!),
        // Spec 2 W6a (§3.8): a pause keeps the conversations open (fix
        // round 1, M-13: after the primary, as on the active card; the
        // card spaces it, C-1).
        FlowSecondaryButton(
          label: loc.dating_chatsTitle,
          onPressed: () => context.push(DatingPaths.chats),
        ),
        // Round 2 (server M-1): as on the active card, before settings.
        if (h.trip != null) tripLink,
        if (settings != null) settings,
      ],
    );
  }

  List<Widget> _errorRows(
    BuildContext context,
    AppLocalizations loc,
    DatingLifecycleError error,
  ) {
    Widget link(String label, String to) => FlowTextLink(
      label: label,
      alignment: AlignmentDirectional.centerStart,
      onPressed: () => context.push(to),
    );
    return switch (error) {
      DatingLifecycleError.pathNotDating => [
        FlowErrorLine(text: loc.dating_errorPathNotDating, liveRegion: true),
        link(loc.dating_openHowYouUse, RouteNames.howYouUseAttune),
      ],
      DatingLifecycleError.consentRequired => [
        FlowErrorLine(text: loc.dating_errorConsent, liveRegion: true),
        link(loc.dating_sectionFinish, DatingPaths.step('privacy')),
      ],
      DatingLifecycleError.profileIncomplete ||
      DatingLifecycleError.activationRequired ||
      DatingLifecycleError.enrollmentIncomplete => [
        FlowErrorLine(text: loc.dating_errorIncomplete, liveRegion: true),
        link(loc.dating_sectionFinish, DatingPaths.step('how')),
      ],
      DatingLifecycleError.resumeGatesNotMet ||
      DatingLifecycleError.notEligible => [
        FlowErrorLine(text: loc.dating_errorResumeGates, liveRegion: true),
      ],
      // Spec 2 W4b (carry 9): the re-check on this phone.
      DatingLifecycleError.reverifyDevice => [const DatingReverifyLine()],
      DatingLifecycleError.busy => [_Calm(loc.dating_busy)],
      DatingLifecycleError.rateLimited => [
        FlowErrorLine(text: loc.dating_errorRateLimited, liveRegion: true),
      ],
      _ => [FlowErrorLine(text: loc.dating_errorGeneric, liveRegion: true)],
    };
  }
}

/// A calm line, read out when it appears (never the error colour).
class _Calm extends StatelessWidget {
  const _Calm(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    this.lines = const [],
    this.children = const [],
    this.onTap,
    this.centered = false,
    this.vertical = Spacing.lg,
    this.lead,
    this.bare = false,
    this.art,
  });

  /// A picture over the heading (decorative: it brings no semantics).
  final Widget? art;

  /// No card around it: it sits on the page.
  final bool bare;

  /// The card's top and bottom padding.
  final double vertical;

  /// A line under the heading that is more than text (Read more).
  final Widget? lead;

  /// The heading and its lines centred (owner 2026-12-15: Set up Dating).
  final bool centered;

  final String title;
  final List<String> lines;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = EdgeInsets.symmetric(
      horizontal: Spacing.lg,
      vertical: vertical,
    );
    final body = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (art != null) ...[
                  // Room above the heads, inside the card (owner
                  // 2026-12-16).
                  Padding(
                    padding: const EdgeInsets.only(top: Spacing.lg),
                    child: art!,
                  ),
                  const SizedBox(height: Spacing.md),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: centered ? TextAlign.center : null,
                    // Centred, it is 26 (owner 2026-12-17; was 30, then
                    // 34, and before that the Me title's size).
                    style: (centered
                            ? theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 26,
                              height: 1.1,
                            )
                            : theme.textTheme.titleMedium)
                        ?.copyWith(
                      color: theme.colorScheme.onSurface,
                      // Bold when centred (owner 2026-12-16).
                      fontWeight:
                          centered ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                ),
                for (final line in lines) ...[
                  const SizedBox(height: Spacing.xs),
                  Text(
                    line,
                    textAlign: centered ? TextAlign.center : null,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (lead != null) ...[
                  const SizedBox(height: Spacing.sm),
                  lead!,
                ],
                for (final (i, child) in children.indexed) ...[
                  // A larger gap between Read more and the first button
                  // (owner 2026-12-16).
                  SizedBox(
                    height: i == 0 && lead != null ? Spacing.lg : Spacing.sm,
                  ),
                  child,
                ],
              ],
            );
    // Bare on the page (owner 2026-12-15: Ready to meet someone?).
    // Its own node, as the card is, so the section's "Dating" region keeps
    // its label.
    if (bare) {
      return Semantics(
        container: true,
        child: Padding(padding: padding, child: body),
      );
    }
    // The curved white card of the homes (owner 2026-12-15).
    return CardInkWell(
      borderRadius: BorderRadiusTokens.floatingNavAll,
      onTap: onTap,
      enableFeedback: onTap != null,
      padding: padding,
      child: body,
    );
  }
}
