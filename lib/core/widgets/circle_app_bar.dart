import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/buttons/app_text_button.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The app's bar (owner 2026-11-30): its back (or close) arrow and its icon
/// actions sit in white circles, on the page's own colour so they show.
/// Icon actions are [CircleIconButton]s; a word ("Save") stays a text button.
///
/// Full-screen photos and videos, Games and Opinions keep a plain [AppBar].
class CircleAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CircleAppBar({
    super.key,
    this.title,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.actions,
    this.centerTitle,
    this.backgroundColor = Colors.transparent,
    this.surfaceTintColor,
    this.elevation,
    this.bottom,
    this.systemOverlayStyle,
  });

  final Widget? title;

  /// A circle of its own ([CircleBackButton], [CircleCloseButton]). Null:
  /// the back or close the route implies, as an [AppBar]'s.
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final List<Widget>? actions;
  final bool? centerTitle;

  /// Transparent: the page's own colour.
  final Color backgroundColor;
  final Color? surfaceTintColor;
  final double? elevation;
  final PreferredSizeWidget? bottom;

  /// The status bar's look; null: worked out from [backgroundColor]. A bar
  /// over a photo passes [SystemUiOverlayStyle.light] for a white clock.
  final SystemUiOverlayStyle? systemOverlayStyle;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  Widget? _leading(BuildContext context) {
    if (leading != null) return leading;
    final route = ModalRoute.of(context);
    if (!automaticallyImplyLeading ||
        !(route?.impliesAppBarDismissal ?? false)) {
      return null;
    }
    return route is PageRoute && route.fullscreenDialog
        ? const CircleCloseButton()
        : const CircleBackButton();
  }

  @override
  Widget build(BuildContext context) {
    final leading = _leading(context);
    final actions = this.actions;
    final last = actions == null || actions.isEmpty ? null : actions.last;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppBar(
      automaticallyImplyLeading: false,
      leading:
          leading == null
              ? null
              : Padding(
                padding: const EdgeInsetsDirectional.only(start: Spacing.md),
                child: Center(child: leading),
              ),
      leadingWidth:
          leading == null ? null : Spacing.md + CircleIconButton.defaultSize,
      title: title,
      centerTitle: centerTitle,
      backgroundColor: backgroundColor,
      surfaceTintColor: surfaceTintColor,
      elevation: elevation,
      bottom: bottom,
      // A see-through bar reads as a dark one, whose clock would be white.
      systemOverlayStyle:
          systemOverlayStyle ??
          (backgroundColor.a == 0
              ? SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarBrightness: dark ? Brightness.dark : Brightness.light,
                statusBarIconBrightness:
                    dark ? Brightness.light : Brightness.dark,
              )
              : null),
      actions:
          last == null
              ? actions
              : [
                ...actions!,
                // A circle keeps the cards' margin; words have their own.
                if (last is! ButtonStyleButton && last is! AppTextButton)
                  const SizedBox(width: Spacing.md),
              ],
    );
  }
}

/// The back arrow in a circle; goes back as [BackButton] does.
class CircleBackButton extends StatelessWidget {
  const CircleBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => CircleIconButton(
    icon: circleBackIcon(context),
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: onPressed ?? () => Navigator.maybePop(context),
  );
}

/// The close cross in a circle; closes as [CloseButton] does.
class CircleCloseButton extends StatelessWidget {
  const CircleCloseButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => CircleIconButton(
    icon: Icons.close,
    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
    onPressed: onPressed ?? () => Navigator.maybePop(context),
  );
}
