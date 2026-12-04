import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';

/// Settings' and the guest tab's legal list: the legal pages the Attune
/// website has (owner 2026-12-02). Terms and Privacy open as they do from
/// sign-up (the website, else the copy in the app); Child Safety Standards
/// opens the website.
class AllLegalDocumentationsScreen extends StatelessWidget {
  const AllLegalDocumentationsScreen({super.key});

  /// The sheet's height: three rows, not the 70% a long document gets
  /// (owner 2026-12-02). It still grows with large text.
  static const double sheetHeight = 360;

  Widget _row(
    BuildContext context,
    DocumentationItem document,
    VoidCallback onTap,
  ) => InfoRowWidget(
    title: document.title,
    subtitle: '',
    icon: document.icon,
    iconColor: document.iconColor,
    backgroundColor: document.iconColor?.withValues(alpha: 0.1),
    avatarRadius: 25.h,
    onTap: onTap,
    showTrailingArrow: false,
  );

  @override
  Widget build(BuildContext context) {
    final childSafety = DocumentationItem(
      id: 'child_safety',
      title: AppLocalizations.of(context)!.childSafetyTitle,
      subtitle: '',
      footerText: '',
      icon: Icons.shield_outlined,
      iconColor: Colors.teal,
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const CircleAppBar(
        automaticallyImplyLeading: false,
        // The sheets' white pill (owner 2026-12-02).
        actions: [PillTextButton()],
      ),
      body: ListView(
        children: [
          // Room under Done (owner 2026-12-02).
          Gap(Spacing.lg.h),
          _row(
            context,
            LegalDocumentationData.privacyPolicy(context),
            () => showPrivacySheet(context),
          ),
          // Room between the links (owner 2026-12-02).
          Gap(Spacing.md.h),
          _row(
            context,
            LegalDocumentationData.termsOfService(context),
            () => showTermsSheet(context),
          ),
          Gap(Spacing.md.h),
          _row(context, childSafety, () => showChildSafetyPage(context)),
        ],
      ),
    );
  }
}
