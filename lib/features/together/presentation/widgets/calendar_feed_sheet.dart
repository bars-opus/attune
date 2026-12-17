import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The link, right after it's made (it can't be shown again: only its hash
/// is kept). Copy for Google; open for Apple Calendar.
Future<void> showCalendarFeedLinkSheet(
  BuildContext context,
  ({String https, String webcal}) links,
) => BottomSheetUtils.showDocumentationBottomSheet<void>(
  context: context,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  widget: _CalendarFeedLinkSheet(links: links),
);

class _CalendarFeedLinkSheet extends StatelessWidget {
  const _CalendarFeedLinkSheet({required this.links});
  final ({String https, String webcal}) links;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        children: [
          BottomSheetHeader(title: l.together_feedSheetTitle),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
            child: SelectableText(
              links.https,
              maxLines: 3,
              style: text.bodySmall,
            ),
          ),
          Gap(Spacing.sm),
          InfoRowWidget(
            title: l.together_feedCopyLink,
            subtitle: l.together_feedCopyHint,
            icon: Icons.copy_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: links.https));
              if (context.mounted) context.showSuccessSnackbar(l.together_feedCopied);
            },
          ),
          // Only Apple Calendar answers webcal:// (Android has no handler).
          if (defaultTargetPlatform == TargetPlatform.iOS) ...[
            AppDivider(),
            InfoRowWidget(
              title: l.together_feedOpenInCalendar,
              subtitle: l.together_feedOpenHint,
              icon: Icons.event_available_rounded,
              showAvatar: false,
              showDivider: false,
              disableTrailing: true,
              onTap: () async {
                var ok = false;
                try {
                  ok = await launchUrl(Uri.parse(links.webcal));
                } catch (_) {}
                if (!ok && context.mounted) {
                  context.showErrorSnackbar(l.together_feedNoCalendarApp);
                }
              },
            ),
          ],
          Padding(
            padding: EdgeInsets.all(Spacing.md.w),
            child: SemanticContainerWidget(
              title: l.together_feedPrivacyTitle,
              content: l.together_feedPrivacyBody,
              icon: Icons.warning_amber_rounded,
              backgroundColor: colorScheme.warning.withValues(alpha: 0.1),
              borderColor: colorScheme.warning,
              iconColor: colorScheme.warning,
              textTheme: text,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
            child: Text(
              l.together_feedRefreshNote,
              style: text.bodySmall,
            ),
          ),
          Gap(Spacing.xl),
        ],
      ),
    );
  }
}
