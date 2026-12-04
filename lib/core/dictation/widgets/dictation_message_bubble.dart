// Dictation (plan 2026-12-03, Task 8): the calm message shown above a mic
// when dictation can't go on. Fixed copy (never a platform string), onSurface
// on surfaceContainerHigh, no error colour anywhere; Open settings where it
// helps. Read out as a live region.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/dictation/dictation_machine.dart' hide Feedback;
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// The fixed copy for [m].
String dictationMessageText(AppLocalizations l, DictationMessage m) =>
    switch (m) {
      DictationMessage.needsPermission => l.dictation_needsPermission,
      DictationMessage.needsPermissionInSettings =>
        l.dictation_needsPermissionInSettings,
      DictationMessage.unavailable => l.dictation_unavailable,
      DictationMessage.noSpeech => l.dictation_noSpeech,
      DictationMessage.network => l.dictation_network,
      DictationMessage.busy => l.dictation_busy,
      DictationMessage.voiceMessageRecording =>
        l.dictation_voiceMessageRecording,
      DictationMessage.full => l.dictation_full,
      DictationMessage.languageUnavailable => l.dictation_languageUnavailable,
      DictationMessage.offlineUnavailable => l.dictation_offlineUnavailable,
    };

/// The widest a message gets; it wraps (also at 200% text).
const double kDictationMessageMaxWidth = 280;

class DictationMessageBubble extends StatelessWidget {
  const DictationMessageBubble({
    super.key,
    required this.message,
    required this.onDismiss,
    this.onOpenSettings,
    this.maxHeight = double.infinity,
  });

  final DictationMessage message;

  /// A tap on the bubble puts it away.
  final VoidCallback onDismiss;

  /// Shown as "Open settings" (only for messages that need Settings).
  final VoidCallback? onOpenSettings;

  /// The room beside the mic; very large text scrolls inside it instead of
  /// overflowing.
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final l =
        AppLocalizations.of(context) ?? lookupAppLocalizations(const Locale('en'));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: kDictationMessageMaxWidth,
        maxHeight: maxHeight,
      ),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onDismiss,
          child: Material(
            color: scheme.surfaceContainerHigh,
            surfaceTintColor: Colors.transparent,
            elevation: 2,
            shadowColor: theme.shadowColor.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(BorderRadiusTokens.md),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Spacing.md,
                Spacing.smMd,
                Spacing.md,
                Spacing.smMd,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dictationMessageText(l, message),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  if (onOpenSettings != null) ...[
                    const SizedBox(height: Spacing.sm),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: PillTextButton(
                        label: l.dictation_openSettings,
                        onPressed: onOpenSettings,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
