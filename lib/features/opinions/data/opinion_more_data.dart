// lib/features/opinions/data/opinion_more_data.dart

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/features/opinions/data/models/opinion_model.dart';
import 'package:attune/features/opinions/presentation/providers/opinion_providers.dart';
import 'package:attune/features/opinions/presentation/providers/opinions_safety_provider.dart';
import 'package:attune/features/opinions/presentation/widgets/need_support_link.dart';
import 'package:attune/features/settings/models/settings_config.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/core/ui/text/large_text.dart';

/// Overflow-menu actions for a single opinion, in the same
/// SettingsConfig/SettingsSection shape ProfileMoreData uses so the row is
/// rendered with the shared SettingsItem widget.
///
/// Blocking the author is intentionally not offered here: FORUM.md's
/// anonymity guarantee means opinions only ever expose `authorHandle` (an
/// opaque HMAC) to the client, never the real `user_id` that
/// ModerationRepository.blockUser requires — there is nothing to block with
/// from this screen. Report (via reportOpinionProvider) is the moderation
/// entry point for opinions today.
class OpinionMoreData {
  static List<SettingsSection> getSections({
    required BuildContext context,
    required WidgetRef ref,
    required OpinionModel opinion,
    required VoidCallback onReport,
    required VoidCallback? onDelete,
    VoidCallback? onHide,
    VoidCallback? onMute,
    VoidCallback? onEdit,
  }) {
    final isOwnPost = opinion.isMine;

    // Edit is offered only on your own post AND only while the 15-minute
    // window is open (§8.11 "Editing"). This is a UX check, not the
    // enforcement — edit_opinion re-checks ownership and the window
    // server-side and raises not_editable regardless. Its job is to avoid
    // showing an action that could only fail: the window can still lapse
    // while the edit screen is open, and that case is handled there.
    final canEdit =
        isOwnPost &&
        onEdit != null &&
        DateTime.now().difference(opinion.createdAt) < kOpinionEditWindow;

    return [
      SettingsSection(
        id: 'opinion_actions',
        title: AppLocalizations.of(context)!.opinions_opinionWord,
        items: [
          // Spec 1 W9b: "Need support now?" on every post, whatever it says
          // (opinions_safety_v1 only). The menu closes first.
          if (ref.read(opinionsSafetyProvider))
            SettingsConfig(
              id: 'need_support',
              title: AppLocalizations.of(context)!.support_needSupportNow,
              subtitle: '',
              icon: Icons.support_outlined,
              type: SettingsItemType.action,
              iconColor: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
              onTap: () {
                Navigator.of(context).pop();
                openSupportNow(context, ref, SupportLinkSource.opinions);
              },
              order: 0,
            ),
          // You cannot report your own post; you can delete it.
          if (!isOwnPost)
            SettingsConfig(
              id: 'report',
              title: AppLocalizations.of(context)!.opinions_report,
              subtitle: '',
              icon: Icons.flag_outlined,
              type: SettingsItemType.destructive,
              iconColor: Colors.red,
              onTap: onReport,
              order: 1,
            ),
          // Hide is the quiet alternative to Report (§8.11 "Muting and
          // hiding"): "not for me" with no moderation implication. Offered on
          // ANY opinion including your own — the opposite gate from Report —
          // since dismissing something from your own feed carries no claim
          // about the content at all. Rendered as a plain action, not
          // destructive: nothing is deleted and no one else is affected.
          if (onHide != null)
            SettingsConfig(
              id: 'hide',
              title: AppLocalizations.of(context)!.opinions_hide,
              subtitle: AppLocalizations.of(context)!.opinions_hideSub,
              icon: Icons.visibility_off_outlined,
              type: SettingsItemType.action,
              iconColor: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
              onTap: onHide,
              order: 2,
            ),
          // Mute, unlike Hide, IS gated on isOwnPost: muting yourself would
          // empty your own posts out of your feeds to no purpose. Mirrors the
          // !isOwnPost gate the Follow button already uses on the card.
          if (!isOwnPost && onMute != null)
            SettingsConfig(
              id: 'mute',
              title: AppLocalizations.of(context)!.opinions_mute,
              subtitle: AppLocalizations.of(context)!.opinions_muteSub,
              icon: Icons.volume_off_outlined,
              type: SettingsItemType.action,
              iconColor: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
              onTap: onMute,
              order: 3,
            ),
          // Own-post, in-window only (see canEdit above). Sits with the other
          // authoring actions rather than the moderation ones, and is a plain
          // action — an edit changes your own text and destroys nothing.
          if (canEdit)
            SettingsConfig(
              id: 'edit',
              title: AppLocalizations.of(context)!.opinions_edit,
              subtitle: AppLocalizations.of(context)!.opinions_editSub,
              icon: Icons.edit_outlined,
              type: SettingsItemType.action,
              iconColor: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
              onTap: onEdit,
              order: 4,
            ),
          SettingsConfig(
            id: 'copy',
            title: AppLocalizations.of(context)!.opinions_copyText,
            subtitle: '',
            icon: Icons.copy_outlined,
            type: SettingsItemType.action,
            iconColor: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.6),
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: opinion.content));
              if (context.mounted) {
                context.showInfoSnackbar(AppLocalizations.of(context)!.opinions_copied);
              }
            },
            order: 4,
          ),
          if (isOwnPost)
            SettingsConfig(
              id: 'delete',
              title: AppLocalizations.of(context)!.opinions_delete,
              subtitle: '',
              icon: Icons.delete_outline,
              type: SettingsItemType.destructive,
              iconColor: Colors.red,
              onTap: onDelete,
              order: 5,
            ),
        ],
      ),
    ];
  }

  /// Report-reason picker, shown after tapping Report. Separate from
  /// [getSections] since it needs its own bottom sheet, not a SettingsItem row.
  static void showReportReasons({
    required BuildContext context,
    required WidgetRef ref,
    required String opinionId,
  }) {
    // Reason list is the FORUM.md §8 set (matches the comment report dialog).
    const reasons = [
      'Identifies a real person', // i18n-ignore: stored reason
      'Harmful or dangerous content', // i18n-ignore: stored reason
      'Explicit sexual content', // i18n-ignore: stored reason
      'Hate speech or discrimination', // i18n-ignore: stored reason
      'Spam', // i18n-ignore: stored reason
      'Other', // i18n-ignore: stored reason
    ];
    // Spec 1 W9b: read once, as the list opens (opinions_safety_v1). The
    // at-risk reason comes first.
    final safety = ref.read(opinionsSafetyProvider);
    final shown = [if (safety) atRiskReportReason, ...reasons];
    showModalBottomSheet<void>(
      context: context,
      // Spec 1 §2.2: with the flag on (the at-risk reason is here), the
      // report sheet never animates; null is today's default.
      sheetAnimationStyle: safety ? AnimationStyle.noAnimation : null,
      builder:
          (sheetContext) => SafeArea(
            // Spec 1 W9b: with the flag on, the seven reasons scroll and let
            // large text through; with it off, six render exactly as before.
            child: _safetySheet(
              safety,
              Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(Spacing.md.w),
                  child: Text(
                    AppLocalizations.of(context)!.opinions_reportThisOpinion,
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                ),
                for (final reason in shown)
                  ListTile(
                    title: Text(
                      opinionReportReasonLabel(
                        AppLocalizations.of(sheetContext)!,
                        reason,
                      ),
                    ),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      // Spec 1 W9b: an at-risk report goes to a person
                      // (priority, never auto-hide), then the thank-you
                      // with the emergency numbers.
                      if (reason == atRiskReportReason) {
                        await sendAtRiskReport(
                          context,
                          ref,
                          () => ref
                              .read(opinionRepositoryProvider)
                              .reportOpinion(
                                opinionId: opinionId,
                                reason: atRiskReportReason,
                              ),
                        );
                        return;
                      }
                      // Spec 1 W9b, flag on: the other reasons' thanks
                      // promises only that the report was sent, and a
                      // failure says so.
                      if (safety) {
                        await sendReport(
                          context,
                          () => ref
                              .read(opinionRepositoryProvider)
                              .reportOpinion(
                                opinionId: opinionId,
                                reason: reason,
                              ),
                        );
                        return;
                      }
                      await ref.read(
                        reportOpinionProvider((
                          opinionId: opinionId,
                          reason: reason,
                        )).future,
                      );
                      if (context.mounted) {
                        context.showInfoSnackbar(
                          AppLocalizations.of(context)!.opinions_reportThanks24,
                        );
                      }
                    },
                  ),
              ],
            ),
            ),
          ),
    );
  }

  static Widget _safetySheet(bool on, Widget child) =>
      on
          ? AllowLargeText(child: SingleChildScrollView(child: child))
          // Spec 1 W10a: flag off, the six reasons scroll only once the
          // phone's text is scaled up; at the normal size, as before.
          : ScrollWhenScaledUp(child: child);
}
