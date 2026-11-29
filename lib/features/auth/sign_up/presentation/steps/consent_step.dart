import 'dart:async';

import 'package:attune/app/documentations/user_manual/data/about_attune_docs.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/app/documentations/user_manual/widgets/all_manual_widget.dart'
    show showUserGuidesSheet;
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/submit_once.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// A5 · Before you start (EULA v2), and A5c "We've updated our terms" for
/// an account that accepted an older version (Spec 1 §3.3, §3.15). Never
/// animated. Bullet 2 is checked against the live AI features by the owner
/// and privacy counsel before production (W2 gate).
class ConsentStep extends StatefulWidget {
  const ConsentStep({
    super.key,
    required this.onAgree,
    required this.onNotNow,
    this.updatedTerms = false,
    this.busy = false,
    this.errorText,
    this.onDeleteAccount,
    this.onDownloadData,
  });

  /// Each keeps the step busy until it has finished.
  final FutureOr<void> Function() onAgree;
  final FutureOr<void> Function() onNotNow;
  final bool updatedTerms;
  final bool busy;
  final String? errorText;

  /// Entry gates fix round (review I-2): A5c's "Delete my account", the
  /// app's deletion confirmation, for someone who won't take the new
  /// terms. Null (A5, no account yet): no link.
  final VoidCallback? onDeleteAccount;

  /// Owner ruling (fix round): A5c's "Download my data", the export
  /// screen. Null (A5): no link.
  final VoidCallback? onDownloadData;

  @override
  State<ConsentStep> createState() => _ConsentStepState();
}

class _ConsentStepState extends State<ConsentStep> with SubmitOnce {
  bool get _busy => widget.busy || submitting;

  /// Agree or Not now, once, however fast either is pressed. Progress
  /// shows on the button that was pressed ([tag]).
  void _run(FutureOr<void> Function() action, Symbol tag) {
    if (_busy) return;
    submitOnce(action, tag: tag);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final errorText = widget.errorText;
    final onDelete = widget.onDeleteAccount;
    final onDownload = widget.onDownloadData;
    // A size down, from the start (owner 2026-11-28); only the title is
    // centred.
    Widget bullet(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        textAlign: TextAlign.start,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
    return FlowFrame(
      title:
          widget.updatedTerms
              ? loc.flow_consentUpdatedTitle
              : loc.flow_consentTitle,
      // Centred side to side (owner 2026-11-28).
      textCentered: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          bullet(loc.flow_consentAdults),
          bullet(loc.flow_consentAi),
          bullet(loc.flow_consentData),
          // Why the links are here (owner 2026-11-28).
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Text(
              loc.flow_consentReadFirst,
              textAlign: TextAlign.start,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          // The documents together on one card, a divider between each
          // (owner 2026-11-28), with room above and below (2026-11-29).
          const SizedBox(height: 8),
          CardInkWell(
            margin: EdgeInsets.zero,
            elevation: 0.5,
            borderRadius: BorderRadiusTokens.xlAll,
            borderColor: Colors.transparent,
            color: theme.colorScheme.surface,
            enableFeedback: false,
            padding: const EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, link) in [
                  (
                    loc.flow_consentTermsLink,
                    () => showTermsSheet(context),
                  ),
                  (
                    loc.flow_consentPrivacyLink,
                    () => showPrivacySheet(context),
                  ),
                  (
                    loc.flow_consentAiLink,
                    () => BottomSheetUtils.showDocumentationBottomSheet(
                      context: context,
                      widget: DocumentationTabView(
                        module: AboutAttuneDocs(),
                        showDocumentationFirst: true,
                      ),
                    ),
                  ),
                  (
                    loc.flow_consentGuidesLink,
                    () => showUserGuidesSheet(context),
                  ),
                ].indexed) ...[
                  if (i > 0) const AppDivider(),
                  FlowTextLink(
                    label: link.$1,
                    // Centred, as the buttons below (owner 2026-11-28).
                    alignment: Alignment.center,
                    onPressed: link.$2,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (errorText != null) ...[
            const SizedBox(height: 12),
            FlowErrorLine(
              text: errorText,
              style: theme.textTheme.bodyMedium,
              liveRegion: true,
            ),
          ],
          // In the body, not the pinned actions: quiet, and never crowding
          // Agree and Not now at large text.
          if (onDelete != null || onDownload != null) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                if (onDownload != null)
                  FlowTextLink(
                    label: loc.flow_downloadMyData,
                    onPressed: _busy ? () {} : onDownload,
                  ),
                if (onDelete != null)
                  FlowTextLink(
                    label: loc.flow_deleteMyAccount,
                    onPressed: _busy ? () {} : onDelete,
                  ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        FlowPrimaryButton(
          label: loc.flow_consentAgree,
          busy: runningTag == #agree,
          onPressed: _busy ? null : () => _run(widget.onAgree, #agree),
        ),
        FlowSecondaryButton(
          label: loc.flow_consentNotNow,
          busy: runningTag == #notNow,
          onPressed: _busy ? null : () => _run(widget.onNotNow, #notNow),
        ),
      ],
    );
  }
}
