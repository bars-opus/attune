import 'package:attune/core/widgets/shop_listview_loading_shimmer.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/account/data/account_sessions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Settings → Where you're signed in (Spec 2; research 06 §3 F7 (1), (2)).
class SignedInDevicesScreen extends ConsumerWidget {
  const SignedInDevicesScreen({super.key});

  static IconData _icon(String? platform) => switch (platform) {
    'ios' => Icons.phone_iphone,
    'android' => Icons.phone_android,
    _ => Icons.devices,
  };

  void _confirmSignOutOthers(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    BottomSheetUtils.showDocumentationBottomSheet(
      maxHeight: 400.h,
      context: context,
      widget: ConfirmationDialog(
        noIcon: true,
        type: ConfirmationType.warning,
        title: loc.account_signOutOthersTitle,
        message: loc.account_signOutOthersMessage,
        confirmText: loc.account_signOutOthersConfirm,
        onConfirm: () async {
          try {
            await ref
                .read(accountSessionsRepositoryProvider)
                .signOutOtherDevices();
            ref.invalidate(signedInDevicesProvider);
            if (context.mounted) {
              context.showSuccessSnackbar(loc.account_signedOutOthers);
            }
          } catch (_) {
            if (context.mounted) {
              context.showErrorSnackbar(loc.account_signOutOthersFailed);
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final devices = ref.watch(signedInDevicesProvider);
    return Scaffold(
      appBar: CircleAppBar(title: Text(loc.account_devicesTitle)),
      body: devices.when(
        // The app's skeleton, a row per phone (owner 2026-12-02).
        loading:
            () => Semantics(
              liveRegion: true,
              label: loc.account_devicesLoading,
              child: const ExcludeSemantics(child: ListviewLoadingShimmer()),
            ),
        error:
            (_, __) => Center(
              child: ErrorStateWidget(
                title: loc.account_devicesLoadFailed,
                subtitle: loc.account_devicesLoadFailedHint,
                onPrimaryAction: () => ref.invalidate(signedInDevicesProvider),
              ),
            ),
        data:
            (list) => ListView(
              padding: EdgeInsets.all(Spacing.lg.w),
              children: [
                // The app's warning box (owner 2026-12-02), its words in
                // onSurface: the warning orange is too faint to read (§2.3).
                SemanticContainerWidget(
                  title: '',
                  content: '',
                  icon: Icons.warning_amber_rounded,
                  backgroundColor: scheme.warning.withValues(alpha: 0.1),
                  borderColor: scheme.warning,
                  iconColor: scheme.warning,
                  textTheme: text,
                  child: Text(
                    loc.account_devicesWarning,
                    style: text.bodyMedium?.copyWith(color: scheme.onSurface),
                  ),
                ),
                Gap(Spacing.md.h),
                for (final d in list)
                  InfoRowWidget(
                    title:
                        d.isCurrent
                            ? loc.account_deviceThisPhone(
                              d.label ?? loc.account_unnamedDevice,
                            )
                            : d.label ?? loc.account_unnamedDevice,
                    subtitle: MyDateFormat.join([
                      loc.account_deviceSignedIn(
                        MyDateFormat.toDate(d.signedInAt.toLocal()),
                      ),
                      loc.account_deviceLastActive(
                        MyDateFormat.toDate(d.lastActiveAt.toLocal()),
                      ),
                    ]),
                    icon: _icon(d.platform),
                    showAvatar: false,
                    showTrailingArrow: false,
                  ),
                Gap(Spacing.lg.h),
                if (list.length <= 1)
                  Text(loc.account_onlyThisPhone, style: text.bodyMedium)
                else
                  AppButton(
                    label: loc.account_signOutOthers,
                    width: double.infinity,
                    onPressed: () => _confirmSignOutOthers(context, ref),
                  ),
              ],
            ),
      ),
    );
  }
}
