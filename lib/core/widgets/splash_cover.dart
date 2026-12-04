import 'package:attune/app/theme/app_colors.dart';
import 'package:attune/core/device/app_icon.dart';
import 'package:flutter/material.dart';

/// The launch screen's look, drawn in the app (owner 2026-12-01): over
/// everything while Attune is off screen, and while the Safety lock checks,
/// so leaving, returning and launching all show one screen.
///
/// Attune's logo only when the phone is known to show Attune's own icon;
/// otherwise (the plain icon, or not known yet) it is a plain page that
/// names no app.
class SplashCover extends StatelessWidget {
  const SplashCover({super.key});

  static const AssetImage logo = AssetImage('assets/images/attune_splash.png');

  /// As wide as the launch screen draws it (flutter_native_splash).
  static const double logoWidth = 110;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AppIconChoice?>(
    valueListenable: knownAppIcon,
    builder:
        (context, icon, _) =>
            icon == AppIconChoice.attune
                ? const ColoredBox(
                  color: LightColors.primary,
                  child: Center(
                    child: ExcludeSemantics(
                      child: Image(image: logo, width: logoWidth),
                    ),
                  ),
                )
                : ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
  );
}
