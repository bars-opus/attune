import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz_providers;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:intl/intl.dart';

import '../../data/together_calendar_mirror.dart' show mirrorTitlesKey;
import '../../data/together_live_activity.dart' show liveTitlesKey;
import '../../data/together_widget_sync.dart' show widgetTitlesKey;
import '../../domain/calendar_feed.dart';
import '../../domain/together_overlay.dart';
import '../../domain/together_prefs.dart';
import '../together_providers.dart';
import 'calendar_feed_sheet.dart';
import 'together_settings_skeleton.dart';

/// What Together may send me. Each switch saves straight away.
Future<void> showTogetherSettingsSheet(
  BuildContext context,
  String relationshipId,
) => BottomSheetUtils.showDocumentationBottomSheet<void>(
  context: context,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  widget: _TogetherSettingsSheet(relationshipId: relationshipId),
);

class _TogetherSettingsSheet extends ConsumerStatefulWidget {
  const _TogetherSettingsSheet({required this.relationshipId});
  final String relationshipId;

  @override
  ConsumerState<_TogetherSettingsSheet> createState() =>
      _TogetherSettingsSheetState();
}

class _TogetherSettingsSheetState
    extends ConsumerState<_TogetherSettingsSheet> {
  // Spec 1b: a surface shows "Next plan" unless this phone turns titles on.
  Widget _titlesRow(String key, String subtitle) {
    final on = ref.watch(togetherSurfaceTitlesProvider(key)).valueOrNull;
    if (on == null) return const SizedBox.shrink();
    return InfoRowWidget(
      key: ValueKey('together_titles_$key'),
      title: AppLocalizations.of(context)!.together_showPlanTitles,
      subtitle: subtitle,
      icon: Icons.title_outlined,
      showAvatar: false,
      showDivider: false,
      isToggleItem: true,
      toggleValue: on,
      onToggleChanged:
          (v) => ref.read(togetherSurfaceTitlesProvider(key).notifier).set(v),
    );
  }

  /// What the switches show: the saved prefs once loaded, flipped at once
  /// on a tap, and put back if the save fails.
  TogetherPrefs? _prefs;

  /// A link being made: one tap at a time.
  bool _feedBusy = false;

  /// An overlay change in flight (Phase 6): one at a time.
  bool _overlayBusy = false;

  Future<void> _save(TogetherPrefs next) async {
    final before = _prefs;
    setState(() => _prefs = next);
    try {
      final saved = await ref
          .read(togetherRepositoryProvider)
          .setPrefs(widget.relationshipId, next);
      if (mounted) setState(() => _prefs = saved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _prefs = before);
      context.showErrorSnackbar(
        AppLocalizations.of(context)!.together_settingsCouldNotSave,
      );
    }
  }

  Future<void> _setMirror(bool on) async {
    final ok = await ref.read(togetherMirrorEnabledProvider.notifier).set(on);
    if (!ok && mounted) {
      // iOS never shows the prompt twice: offer the way back.
      final l = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.together_settingsCalendarAccessOff),
          action: SnackBarAction(
            label: l.together_settingsOpenSettings,
            onPressed: () => ref.read(deviceBusySourceProvider).openSettings(),
          ),
        ),
      );
    }
  }

  Future<void> _setOverlay(OverlayLevel next, OverlayLevel current) async {
    if (_overlayBusy || next == current) return;
    setState(() => _overlayBusy = true);
    final repo = ref.read(togetherRepositoryProvider);
    final source = ref.read(deviceBusySourceProvider);
    try {
      if (current == OverlayLevel.off && !await source.requestAccess()) {
        if (mounted) {
          // iOS never shows the prompt twice: offer the way back.
          final l = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.together_settingsCalendarAccessOff),
              action: SnackBarAction(
                label: l.together_settingsOpenSettings,
                onPressed: () => source.openSettings(),
              ),
            ),
          );
        }
        return;
      }
      await repo.setOverlay(widget.relationshipId, next);
      ref.invalidate(togetherOverlayProvider(widget.relationshipId));
      if (next != OverlayLevel.off) {
        await syncBusyTimes(
          repo,
          source,
          widget.relationshipId,
          DateTime.now(),
        );
      }
      ref.invalidate(togetherFreeWindowsProvider(widget.relationshipId));
      ref.invalidate(togetherBusyStripsProvider(widget.relationshipId));
    } catch (_) {
      if (mounted) {
        context.showErrorSnackbar(
          AppLocalizations.of(context)!.together_settingsCouldNotSave,
        );
      }
    } finally {
      if (mounted) setState(() => _overlayBusy = false);
    }
  }

  Future<void> _newLink() async {
    if (_feedBusy) return;
    setState(() => _feedBusy = true);
    try {
      final token =
          await ref.read(togetherRepositoryProvider).createCalendarFeed();
      ref.invalidate(togetherCalendarFeedProvider);
      if (!mounted) return;
      await showCalendarFeedLinkSheet(
        context,
        calendarFeedLinks(ref.read(togetherSupabaseUrlProvider), token),
      );
    } catch (_) {
      if (mounted) {
        context.showErrorSnackbar(
          AppLocalizations.of(context)!.together_actionFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _feedBusy = false);
    }
  }

  Future<void> _turnOff() async {
    final l = AppLocalizations.of(context)!;
    final ok = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.info,
      title: l.together_settingsTurnOffTitle,
      message: l.together_settingsTurnOffMessage,
      confirmText: l.together_settingsTurnOffConfirm,
      cancelText: l.together_keepIt,
    );
    if (ok != true || !mounted) return;
    try {
      await ref.read(togetherRepositoryProvider).revokeCalendarFeed();
      ref.invalidate(togetherCalendarFeedProvider);
    } catch (_) {
      if (mounted) {
        context.showErrorSnackbar(
          AppLocalizations.of(context)!.together_actionFailed,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final partner =
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull ??
        l.together_yourPartner;
    _prefs ??=
        ref.watch(togetherPrefsProvider(widget.relationshipId)).valueOrNull;
    final prefs = _prefs;
    // Only a known state offers an action: "turn on" while the status is
    // unknown would silently replace a live link (Phase 5 review #2).
    final feedAsync = ref.watch(togetherCalendarFeedProvider);
    final feed = feedAsync.valueOrNull;
    final overlay = ref.watch(togetherOverlayProvider(widget.relationshipId));
    // Only a known value gets a switch (no "off" while it's still loading).
    final widgetOn = ref.watch(togetherWidgetEnabledProvider).valueOrNull;
    // Only on phones that can show it, and only once its value is known.
    final liveSupported =
        ref.watch(togetherLiveSupportedProvider).valueOrNull ?? false;
    final liveOn = ref.watch(togetherLiveEnabledProvider).valueOrNull;
    final mirrorOn = ref.watch(togetherMirrorEnabledProvider).valueOrNull;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        children: [
          BottomSheetHeader(title: l.together_settingsTitle),
          AppDivider(),
          if (prefs == null)
            // Morning summary and big days, while they load.
            const TogetherSettingsSkeleton(rows: 2)
          else ...[
            InfoRowWidget(
              title: l.together_morningSummary,
              subtitle: l.together_morningSummaryHint,
              icon: Icons.wb_twilight_rounded,
              showAvatar: false,
              showDivider: false,
              isToggleItem: true,
              toggleValue: prefs.dailySummary,
              onToggleChanged: (v) => _save(prefs.copyWith(dailySummary: v)),
            ),
            AppDivider(),
            InfoRowWidget(
              title: l.together_bigDays(partner),
              subtitle: l.together_bigDaysHint,
              icon: Icons.favorite_border_rounded,
              showAvatar: false,
              showDivider: false,
              isToggleItem: true,
              toggleValue: prefs.careNudges,
              onToggleChanged: (v) => _save(prefs.copyWith(careNudges: v)),
            ),
          ],
          AppDivider(),
          Padding(
            padding: EdgeInsets.fromLTRB(
              Spacing.md.w,
              Spacing.md,
              Spacing.md.w,
              Spacing.xs,
            ),
            child: Text(
              l.together_freeTimeHeading,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
            child: Text(
              l.together_freeTimePrivacy,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          overlay.when(
            // The three Free time together choices, while they load.
            loading: () => const TogetherSettingsSkeleton(rows: 3),
            error:
                (_, __) => InfoRowWidget(
                  title: l.together_couldNotLoadThis,
                  subtitle: l.together_tapToTryAgain,
                  icon: Icons.refresh_rounded,
                  showAvatar: false,
                  showDivider: false,
                  disableTrailing: true,
                  onTap:
                      () => ref.invalidate(
                        togetherOverlayProvider(widget.relationshipId),
                      ),
                ),
            data:
                (level) => Column(
                  children: [
                    // Room between the note and the choices (owner
                    // 2026-12-08).
                    const Gap(Spacing.md),
                    for (final (value, title) in [
                      (OverlayLevel.off, l.together_overlayOff),
                      (OverlayLevel.freeWindows, l.together_overlayFree),
                      (OverlayLevel.strips, l.together_overlayStrips(partner)),
                    ])
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: Spacing.md.w,
                        ),
                        child: AppChoiceCard(
                          label: title,
 labelStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
 fontSize: 14.sp,
 fontWeight: FontWeight.w500,
 ),
                          selected: value == level,
                          enabled: !_overlayBusy,
                          onTap: () {
                            if (value != level) _setOverlay(value, level);
                          },
                        ),
                      ),
                  ],
                ),
          ),
          if (widgetOn != null) ...[
            AppDivider(),
            InfoRowWidget(
              title: l.together_widgetTitle,
              subtitle: l.together_widgetPrivacy,
              icon: Icons.widgets_outlined,
              showAvatar: false,
              showDivider: false,
              isToggleItem: true,
              toggleValue: widgetOn,
              onToggleChanged:
                  (v) =>
                      ref.read(togetherWidgetEnabledProvider.notifier).set(v),
            ),
            if (widgetOn == true) _titlesRow(widgetTitlesKey, l.together_titlesOnPhone),
          ],
          if (liveSupported && liveOn != null) ...[
            AppDivider(),
            InfoRowWidget(
              title: l.together_liveTitle,
              subtitle: l.together_livePrivacy,
              icon: Icons.lock_clock_outlined,
              showAvatar: false,
              showDivider: false,
              isToggleItem: true,
              toggleValue: liveOn,
              onToggleChanged:
                  (v) => ref.read(togetherLiveEnabledProvider.notifier).set(v),
            ),
            if (liveOn == true) _titlesRow(liveTitlesKey, l.together_titlesOnPhone),
          ],
          if (mirrorOn != null) ...[
            AppDivider(),
            InfoRowWidget(
              title: l.together_mirrorTitle,
              subtitle: l.together_mirrorPrivacy,
              icon: Icons.event_available_outlined,
              showAvatar: false,
              showDivider: false,
              isToggleItem: true,
              toggleValue: mirrorOn,
              onToggleChanged: (v) => _setMirror(v),
            ),
            if (mirrorOn == true)
              _titlesRow(mirrorTitlesKey, l.together_titlesInCalendar),
          ],
          AppDivider(),
          Padding(
            padding: EdgeInsets.fromLTRB(
              Spacing.md.w,
              Spacing.md,
              Spacing.md.w,
              Spacing.xs,
            ),
            child: Text(
              l.together_yourCalendarApp,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (feed == null && feedAsync.hasError)
            InfoRowWidget(
              title: l.together_feedCheckFailed,
              subtitle: l.together_tapToTryAgain,
              icon: Icons.refresh_rounded,
              showAvatar: false,
              showDivider: false,
              disableTrailing: true,
              onTap: () => ref.invalidate(togetherCalendarFeedProvider),
            )
          else if (feed == null)
            // The calendar link's row, while its status loads.
            const TogetherSettingsSkeleton(rows: 1)
          else if (feed.active) ...[
            InfoRowWidget(
              title: l.together_feedActive,
              subtitle: l.together_feedOnSince(
                DateFormat.MMMd().format(feed.since ?? DateTime.now()),
              ),
              icon: Icons.event_available_rounded,
              showAvatar: false,
              showDivider: false,
              disableTrailing: true,
            ),
            AppDivider(),
            InfoRowWidget(
              title: l.together_feedNewLink,
              subtitle: l.together_feedNewLinkHint,
              icon: Icons.link_rounded,
              showAvatar: false,
              showDivider: false,
              disableTrailing: true,
              onTap: _feedBusy ? null : _newLink,
            ),
            AppDivider(),
            InfoRowWidget(
              title: l.together_settingsTurnOffConfirm,
              subtitle: '',
              icon: Icons.link_off_rounded,
              iconColor: Theme.of(context).colorScheme.error,
              showAvatar: false,
              showDivider: false,
              disableTrailing: true,
              onTap: _turnOff,
            ),
          ] else
            InfoRowWidget(
              title: l.together_feedShow,
              subtitle: l.together_feedShowHint,
              icon: Icons.calendar_month_outlined,
              showAvatar: false,
              showDivider: false,
              disableTrailing: true,
              onTap: _feedBusy ? null : _newLink,
            ),
          Gap(Spacing.xl),
        ],
      ),
    );
  }
}
