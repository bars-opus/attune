import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/features/location/data/location_safety_note_store.dart';
import 'package:attune/features/location/domain/location_request.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Before the first live share and the first request (send location
/// phase 3): the first-use note, once per person. True to go on; false
/// ("Not now", the close, or put away) stops whatever was about to happen.
///
/// If the phone cannot say whether it was seen, the note shows: shown
/// twice is better than never.
Future<bool> confirmLocationFirstUse(
  BuildContext context, {
  required LocationSafetyNoteStore store,
  required String userKey,
}) async {
  var seen = false;
  try {
    seen = await store.firstUseSeen(userKey);
  } catch (_) {}
  if (seen) return true;
  if (!context.mounted) return false;
  final go = await showLocationFirstUseNote(context);
  if (go) {
    try {
      await store.markFirstUseSeen(userKey);
    } catch (_) {}
  }
  return go;
}

/// The note itself. True for Continue.
Future<bool> showLocationFirstUseNote(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const LocationFirstUseNote(),
    ) ??
    false;

/// "Share your location only because you want to…", a link to the app's
/// support resources, the emergency line, then Continue or Not now.
class LocationFirstUseNote extends StatelessWidget {
  const LocationFirstUseNote({super.key});

  /// Opens Support (the safety resources screen) over the note; the note is
  /// still there on the way back.
  static void openSupport(BuildContext context) =>
      GoRouter.maybeOf(context)?.push(RouteNames.safetyResources);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AllowLargeText(
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Spacing.md,
            0,
            Spacing.md,
            Spacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BottomSheetHeader(
                title: AppLocalizations.of(context)!.location_beforeYouAsk,
                close: true,
                onPressed: () => Navigator.of(context).pop(false),
              ),
              Text(
                locationFirstUseNoteText(AppLocalizations.of(context)!),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: Spacing.xs),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: scheme.primary,
                    padding: Spacing.horizontalSm,
                  ),
                  onPressed: () => openSupport(context),
                  icon: const Icon(Icons.support_outlined, size: 20),
                  label: Text(AppLocalizations.of(context)!.location_seeSupport),
                ),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                locationEmergencyText(AppLocalizations.of(context)!),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface.withValues(
                    alpha: OpacityTokens.secondaryText,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.lg),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(AppLocalizations.of(context)!.location_continue),
              ),
              const SizedBox(height: Spacing.sm),
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: scheme.onSurface,
                ),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(AppLocalizations.of(context)!.location_notNow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
