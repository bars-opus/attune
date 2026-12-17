import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/circular_documentation_container.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/localization/l10n_of.dart';

/// Confirmation dialog types for different risk levels
enum ConfirmationType {
  warning, // High risk (delete, sign out)
  info, // Neutral confirmation
  success, // Positive action confirmation
  destructive, // Irreversible action (delete account)
}

class ConfirmationDialog extends StatefulWidget {
  final ConfirmationType type;
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final bool showCancel;
  final bool dismissible;
  final bool noIcon;

  final IconData? icon;

  /// Opt-in busy confirm (settings audit R1): when given, confirming keeps
  /// the sheet open with the confirm button busy, Cancel off and the sheet
  /// held (no Back, no tap outside) until this completes; a second tap does
  /// nothing. Then the sheet closes and [onConfirm] runs. Should not throw:
  /// the caller keeps its own outcome. Without it, confirming closes the
  /// sheet and calls [onConfirm] at once, as before.
  final Future<void> Function()? onConfirmAsync;

  /// Drawn under the message and scrolls with it (Subscriptions phase 2:
  /// the delete-account store notice). Null: exactly as before.
  final Widget? messageFooter;

  const ConfirmationDialog({
    super.key,
    required this.type,
    required this.title,
    required this.message,
    required this.confirmText,
    this.cancelText = 'Cancel',
    required this.onConfirm,
    this.onCancel,
    this.showCancel = true,
    this.dismissible = true,
    this.icon,
    this.noIcon = false,
    this.onConfirmAsync,
    this.messageFooter,
  });

  @override
  State<ConfirmationDialog> createState() => _ConfirmationDialogState();

  /// Helper method to show the dialog
  static Future<bool> show({
    required BuildContext context,
    required ConfirmationType type,
    required String title,
    required String message,
    required String confirmText,
    String cancelText = 'Cancel',
    bool noIcon = true,
    // Drawn at the phone's own large text, past the shell's 1.0 clamp, for a
    // confirmation that carries a privacy note (Find support's call and
    // link confirms, final review I-1). Off: as every other sheet.
    bool allowLargeText = false,
  }) async {
    // Put away without a choice (a tap outside, Back, a drag) is a no: the
    // answer is always given, so a caller never waits for ever.
    var confirmed = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth:
            MediaQuery.sizeOf(context).shortestSide > Breakpoints.mobile
                ? ContentWidth.sheet
                : double.infinity,
      ),
      builder:
          (context) => _MaybeLargeText(
            allow: allowLargeText,
            child: Material(
              color: Theme.of(context).colorScheme.background,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(BorderRadiusTokens.xl),
              ),
              clipBehavior: Clip.antiAlias,
              // Clear of the home indicator.
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.md,
                    Spacing.md,
                    Spacing.md,
                    Spacing.sm,
                  ),
                  child: ConfirmationDialog(
                    type: type,
                    title: title,
                    message: message,
                    confirmText: confirmText,
                    cancelText: cancelText,
                    noIcon: noIcon,
                    onConfirm: () => confirmed = true,
                  ),
                ),
              ),
            ),
          ),
    );
    return confirmed;
  }
}

class _ConfirmationDialogState extends State<ConfirmationDialog> {
  bool _busy = false;

  ConfirmationType get type => widget.type;
  String get title => widget.title;
  String get message => widget.message;
  String get confirmText => widget.confirmText;
  String get cancelText => widget.cancelText;
  bool get showCancel => widget.showCancel;
  bool get noIcon => widget.noIcon;
  IconData? get icon => widget.icon;

  Future<void> _confirm() async {
    final work = widget.onConfirmAsync;
    if (work == null) {
      Navigator.of(context).pop();
      widget.onConfirm();
      return;
    }
    if (_busy) return;
    setState(() => _busy = true);
    SemanticsService.announce(
      l10nOf(context).core_oneMoment,
      Directionality.of(context),
    );
    try {
      await work();
    } catch (_) {
      // The caller keeps its own outcome; the sheet still closes.
    }
    if (mounted) {
      setState(() => _busy = false);
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Navigator.of(context).pop();
      }
    }
    widget.onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Held while the busy confirm runs (onConfirmAsync).
      canPop: !_busy,
      child: ConstrainedBox(
      constraints: BoxConstraints(
        // Spec 1 W10a: grows with the phone's text size above 1.0 (350 at
        // the normal size and below, as before), so large text never
        // overflows it.
        maxHeight:
            350.h *
            math.max(1.0, MediaQuery.textScalerOf(context).scale(10) / 10),
        minHeight: 150.h, // Set minimum height
      ),
      child: CircularDocumentationContainer(
        // See-through (owner 2026-12-02): the sheet it sits in already
        // draws the background, so a second one inside showed as a panel
        // within the panel.
        color: Colors.transparent,
        // Custom padding or default from container
        padding: 10.h,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Header with icon
            if (!noIcon) _buildHeader(context),
            Gap(Spacing.md.h),

            // Title
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            Gap(Spacing.sm.h),

            // Message. Scrolls only when it would not fit (a small phone,
            // large text), so the buttons below always stay on screen and
            // tappable; when it fits, the layout is exactly as before.
            if (message.isNotEmpty)
              Flexible(
                child: SingleChildScrollView(
                  child: _withFooter(Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  )),
                ),
              ),
            Gap(Spacing.xl.h),

            // Action buttons
            _buildActions(context),
          ],
        ),
      ),
      ),
    );
  }

  Widget _withFooter(Widget message) {
    final footer = widget.messageFooter;
    if (footer == null) return message;
    return Column(mainAxisSize: MainAxisSize.min, children: [message, footer]);
  }

  Widget _buildHeader(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    Color getIconColor() {
      switch (type) {
        case ConfirmationType.warning:
          return colorScheme.error;
        case ConfirmationType.destructive:
          return colorScheme.error;
        case ConfirmationType.info:
          return colorScheme.primary;
        case ConfirmationType.success:
          return colorScheme.primary;
      }
    }

    IconData getIcon() {
      switch (type) {
        case ConfirmationType.warning:
          return Icons.warning_amber_rounded;
        case ConfirmationType.destructive:
          return Icons.delete_forever_rounded;
        case ConfirmationType.info:
          return Icons.info_outline_rounded;
        case ConfirmationType.success:
          return Icons.check_circle_outline_rounded;
      }
    }

    return Center(
      child: Container(
        padding: EdgeInsets.all(Spacing.md.w),
        decoration: BoxDecoration(
          color: getIconColor().withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon ?? getIcon(),
          size: IconSizes.lg.h,
          color: getIconColor(),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Cancel button
        AppButton(
          label: confirmText,
          onPressed: _confirm,
          isLoading: _busy,
          elevation: 1,
          size: ButtonSize.small,
          width: double.infinity,
          padding: Spacing.horizontalMd,
          // At least a 48 dp target.
          height: math.max(40.h, Spacing.xxl),
          textColor: _getConfirmButtonTextColor(colorScheme),
          customColor: _getConfirmButtonColor(colorScheme),
        ),
        Gap(Spacing.md.h),

        if (showCancel) ...[
          AppButton(
            elevation: 0,
            // At least a 48 dp target.
            height: math.max(40.h, Spacing.xxl),
            label: cancelText,
            isDisabled: _busy,
            onPressed: () {
              if (_busy) return;
              Navigator.of(context).pop();
              widget.onCancel?.call();
            },
            textColor: colorScheme.onBackground,
            padding: Spacing.horizontalMd,
            // variant: ButtonVariant.outline,
            size: ButtonSize.small,
            width: double.infinity,
            // textColor: colorScheme.onSurface,
            customColor: colorScheme.onBackground.withOpacity(.1),
          ),
        ],

        // Confirm button
      ],
    );
  }

  Color _getConfirmButtonColor(ColorScheme colorScheme) {
    switch (type) {
      case ConfirmationType.destructive:
        return colorScheme.error;
      case ConfirmationType.warning:
        return colorScheme.primary;
      case ConfirmationType.info:
        return colorScheme.primary;
      case ConfirmationType.success:
        return colorScheme.primary;
    }
  }

  Color _getConfirmButtonTextColor(ColorScheme colorScheme) {
    switch (type) {
      case ConfirmationType.destructive:
        return colorScheme.onError;
      case ConfirmationType.warning:
        return colorScheme.onErrorContainer;
      case ConfirmationType.info:
        return colorScheme.onPrimary;
      case ConfirmationType.success:
        return colorScheme.onPrimary;
    }
  }
}

class _MaybeLargeText extends StatelessWidget {
  const _MaybeLargeText({required this.allow, required this.child});

  final bool allow;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      allow ? AllowLargeText(child: child) : child;
}
