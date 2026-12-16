import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/location/domain/location_request.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:attune/features/location/presentation/providers/location_request_providers.dart';
import 'package:attune/features/location/presentation/widgets/send_location_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// "Request location" in the location picker (SendLocationSheet.leadingRows,
/// next to "Share live location"). A soft ask: the partner sees "Kofi
/// would like to know where you are" with Share my location, and nothing
/// tells the asker whether it was seen or answered. The first time, the
/// first-use note comes first. One per hour (the server says when the next
/// is allowed).
class RequestLocationRow extends ConsumerStatefulWidget {
  const RequestLocationRow({
    super.key,
    required this.relationshipId,
    required this.partnerName,
  });

  final String relationshipId;

  /// For the row's line ("Ask Ama where they are").
  final String? partnerName;

  @override
  ConsumerState<RequestLocationRow> createState() => _RequestLocationRowState();
}

class _RequestLocationRowState extends ConsumerState<RequestLocationRow> {
  bool _busy = false;

  Future<void> _request() async {
    if (_busy) return;
    final gate = ref.read(liveShareFirstUseGateProvider);
    if (!await gate(context) || !mounted) return;

    setState(() => _busy = true);
    final outcome = await ref
        .read(locationRequestRepositoryProvider)
        .send(widget.relationshipId);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome.status) {
      case LocationRequestStatus.sent:
        Navigator.of(context).pop(const SendLocationResult(requestSent: true));
      case LocationRequestStatus.tooSoon:
        _say(locationRequestTooSoonSentence(AppLocalizations.of(context)!, outcome.nextAt!));
      case LocationRequestStatus.notOpen:
        _say(locationRequestNotOpenSentence(AppLocalizations.of(context)!));
      case LocationRequestStatus.failed:
        _say(locationRequestFailedSentence(AppLocalizations.of(context)!));
    }
  }

  void _say(String text) {
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final name = locationPartnerName(widget.partnerName) ?? AppLocalizations.of(context)!.location_yourPartnerLower;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: InfoRowWidget(
        title: AppLocalizations.of(context)!.location_requestTitle,
        subtitle:
            _busy
                ? AppLocalizations.of(context)!.location_requestSending
                : AppLocalizations.of(context)!.location_requestSub(name),
        icon: Icons.person_pin_circle_outlined,
        onTap: _busy ? null : () => unawaited(_request()),
        disableTrailing: true,
        titleMaxLines: 2,
        subTitleMaxLines: 3,
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.xs,
        ),
      ),
    );
  }
}
