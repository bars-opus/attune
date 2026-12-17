// lib/features/quiz/presentation/widgets/attachment_deep_dive.dart
//
// Owner 2026-12-17: most people don't know what attachment styles are, so
// the attachment result links to "Attachment styles, a deep dive", a
// manual guide (AttachmentStylesDocs) with FAQs. The deep dive into the
// result itself sits under the buttons (AttachmentResultDeepDiveSection).
import 'package:attune/app/documentations/user_manual/data/attachment_styles_docs.dart';
import 'package:attune/core/utils/exports/export_screens.dart';

/// The link's words on the attachment result.
const attachmentDeepDiveLink = 'A deep dive into attachment styles';

/// Opens the guide in the sheet, as the Hard moment sheet opens its own.
/// The link sits on the page's dark top, so the sheet opens from the
/// navigator's context: it takes the app's own theme, light or dark, not
/// the dark top's (owner 2026-12-17).
Future<void> showAttachmentDeepDive(BuildContext context) =>
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: Navigator.of(context).context,
      showButtons: false,
      widget: DocumentationTabView(module: AttachmentStylesDocs()),
    );

/// The blue link under the bars (owner 2026-12-17), in the note's info
/// colour, a 48 dp target.
class AttachmentDeepDiveLink extends StatelessWidget {
  const AttachmentDeepDiveLink({super.key});

  @override
  Widget build(BuildContext context) {
    final info =
        AppColors(Theme.of(context).brightness == Brightness.dark).info;
    return Center(
      child: Semantics(
        link: true,
        button: true,
        label: attachmentDeepDiveLink,
        excludeSemantics: true,
        onTap: () => showAttachmentDeepDive(context),
        child: InkWell(
          key: const ValueKey('attachment-deep-dive-link'),
          borderRadius: BorderRadius.circular(8),
          onTap: () => showAttachmentDeepDive(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Spacing.sm.w),
              child: Center(
                widthFactor: 1,
                child: Text(
                  attachmentDeepDiveLink,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: info,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: info,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
