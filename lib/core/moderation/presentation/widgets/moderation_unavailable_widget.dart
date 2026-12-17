// lib/features/moderation/presentation/widgets/moderation_unavailable_widget.dart

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/localization/l10n_of.dart';


class ModerationUnavailableWidget extends StatelessWidget {
  final String type; // 'profile', 'content', 'chat'
  final VoidCallback? onGoBack;

  const ModerationUnavailableWidget({
    super.key,
    required this.type,
    this.onGoBack,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    String title;
    String message;
    IconData icon;

    switch (type) {
      case 'profile':
        title = l10nOf(context).core_moderationProfileUnavailableTitle;
        message = l10nOf(context).core_moderationProfileUnavailableMessage;
        icon = Icons.block_outlined;
        break;
      case 'content':
        title = l10nOf(context).core_moderationContentUnavailableTitle;
        message = l10nOf(context).core_moderationContentUnavailableMessage;
        icon = Icons.visibility_off_outlined;
        break;
      case 'chat':
        title = l10nOf(context).core_moderationChatUnavailableTitle;
        message = l10nOf(context).core_moderationChatUnavailableMessage;
        icon = Icons.chat_bubble_outline;
        break;
      default:
        title = l10nOf(context).core_moderationUnavailableTitle;
        message = l10nOf(context).core_moderationUnavailableMessage;
        icon = Icons.error_outline;
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.all(Spacing.xl.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: colorScheme.onSurface.withOpacity(0.5)),
            Gap(Spacing.lg.h),
            Text(
              title,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            Gap(Spacing.md.h),
            Text(
              message,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onGoBack != null) ...[
              Gap(Spacing.xl.h),
              AppButton(
                label: l10nOf(context).errorGoBack,
                onPressed: onGoBack,
                // size: ButtonSize.medium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
