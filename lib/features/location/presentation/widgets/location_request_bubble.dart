import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/buttons/app_text_button.dart';
import 'package:attune/features/location/domain/location_request.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// A location request in the chat (send location phase 3). The one asked:
/// "Kofi would like to know where you are" with Share my location, which
/// opens the location picker (one place, or live for a set time). The one
/// asking: "You asked Ama where they are", nothing more. No answered,
/// declined, ignored or seen state: not answering looks the same as not
/// seeing it.
class LocationRequestMessageBubble extends StatelessWidget {
  const LocationRequestMessageBubble({
    super.key,
    required this.isMine,
    required this.partnerName,
    this.onShareLocation,
    this.foregroundColor,
  });

  final bool isMine;

  /// The partner's name (the asker for the one asked, the one asked for
  /// the asker). A generic stand-in reads "your partner".
  final String? partnerName;

  /// Opens the location picker for the one asked. Null (e.g. a read-only
  /// chat): no button.
  final VoidCallback? onShareLocation;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colour = foregroundColor ?? Theme.of(context).colorScheme.onSurface;
    final title = locationRequestCardText(
      AppLocalizations.of(context)!,
      isMine: isMine,
      partnerName: partnerName,
    );
    final share = onShareLocation;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.person_pin_circle_outlined,
                size: 20,
                color: colour,
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Flexible(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colour,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        if (!isMine && share != null)
          AppTextButton(
            text: AppLocalizations.of(context)!.location_shareMine,
            alignment: Alignment.centerLeft,
            minimumSize: const Size(44, 44),
            textColor: colour,
            onPressed: share,
          ),
      ],
    );
  }
}
