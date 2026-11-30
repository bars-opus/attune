import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';

/// Settings' and the guest tab's legal list: each row opens its document.
/// Terms and Privacy open as they do from sign-up (the website, else the
/// copy in the app); the other two open the copy in the app.
class AllLegalDocumentationsScreen extends StatelessWidget {
  const AllLegalDocumentationsScreen({super.key});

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

  void _openCopy(BuildContext context, DocumentationItem document) =>
      BottomSheetUtils.showDocumentationBottomSheet<void>(
        context: context,
        document: document,
        showButtons: false,
      );

  @override
  Widget build(BuildContext context) {
    final eula = LegalDocumentationData.eula(context);
    final sharing = LegalDocumentationData.dataSharingAgreement(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const CircleAppBar(
        automaticallyImplyLeading: false,
        actions: [AppTextButton()],
      ),
      body: ListView(
        children: [
          Gap(Spacing.md.h),
          _row(
            context,
            LegalDocumentationData.privacyPolicy(context),
            () => showPrivacySheet(context),
          ),
          _row(
            context,
            LegalDocumentationData.termsOfService(context),
            () => showTermsSheet(context),
          ),
          _row(context, eula, () => _openCopy(context, eula)),
          _row(context, sharing, () => _openCopy(context, sharing)),
        ],
      ),
    );
  }
}
