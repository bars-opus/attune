import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/splash_cover.dart';
import 'package:attune/features/help/presentation/help_center_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// "2.0.0 (130)", read from the installed app, so it is never stale.
final appVersionLabelProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.buildNumber.isEmpty
      ? info.version
      : '${info.version} (${info.buildNumber})';
});

/// Settings -> About Attune (owner 2026-12-02): the name, the real version
/// (a tap copies it for support), one line on what Attune is, the links
/// worth having, and the copyright. Nothing a debug screen would show.
class AppInfoWidget extends ConsumerWidget {
  const AppInfoWidget({super.key});

  Future<void> _copyVersion(BuildContext context, String version) async {
    await Clipboard.setData(ClipboardData(text: 'Attune $version'));
    if (!context.mounted) return;
    HapticFeedback.selectionClick();
    context.showInfoSnackbar(AppLocalizations.of(context)!.appInfoVersionCopied);
  }

  void _open(BuildContext context, String url) =>
      UrlLauncherUtils.launchUrlWithFeedback(
        context: context,
        url: url,
        mode: LaunchMode.inAppBrowserView,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final loc = AppLocalizations.of(context)!;
    final version = ref.watch(appVersionLabelProvider).valueOrNull;
    final rows = [
      (
        Icons.favorite_outline_rounded,
        loc.appInfoWhy,
        loc.appInfoWhySubtitle,
        () => _open(context, AppConstants.whyAttuneUrl),
      ),
      (
        Icons.public_rounded,
        loc.appInfoWebsite,
        'barsopus.com/attune',
        () => _open(context, AppConstants.attuneUrl),
      ),
      (
        Icons.mail_outline_rounded,
        loc.appInfoSupportEmail,
        AppConstants.supportEmail,
        () => contactSupport(context),
      ),
      (
        Icons.description_outlined,
        loc.appInfoLicences,
        loc.appInfoLicencesSubtitle,
        () => context.push(RouteNames.licenses),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Spacing.lg),
        Center(
          child: ExcludeSemantics(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: LightColors.primary,
                borderRadius: BorderRadius.circular(BorderRadiusTokens.xl),
              ),
              padding: const EdgeInsets.all(Spacing.md),
              child: const Image(image: SplashCover.logo),
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        Semantics(
          header: true,
          child: Text(
            AppConstants.appName,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        // Shown once read; a tap copies it, for a message to support.
        if (version != null)
          Center(
            child: Semantics(
              button: true,
              label: '${loc.appInfoVersion} $version',
              hint: loc.appInfoCopyVersionHint,
              excludeSemantics: true,
              onTap: () => _copyVersion(context, version),
              child: InkWell(
                borderRadius: BorderRadius.circular(BorderRadiusTokens.full),
                onTap: () => _copyVersion(context, version),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.md,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${loc.appInfoVersion} $version',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: Spacing.xs),
                        Icon(
                          Icons.copy_rounded,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          const SizedBox(height: 48),
        const SizedBox(height: Spacing.sm),
        Text(
          loc.appInfoAbout,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: Spacing.xl),
        CardInkWell(
          margin: EdgeInsets.zero,
          enableFeedback: false,
          // Settings' groups' height (owner 2026-12-02).
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.lg,
          ),
          child: Column(
            children: [
              for (final (i, (icon, title, line, onTap)) in rows.indexed)
                InfoRowWidget(
                  title: title,
                  subtitle: line,
                  icon: icon,
                  showAvatar: false,
                  showTrailingArrow: true,
                  showDivider: i < rows.length - 1,
                  onTap: onTap,
                ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.xl),
        Text(
          AppConstants.appCopyright,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Spacing.xl),
      ],
    );
  }
}
