import 'package:attune/features/ai_assistant/data/repositories/assistant_error.dart';
import 'package:attune/features/safety/presentation/outside_perspective_screen.dart';
import 'package:attune/features/safety/presentation/screens/safety_resources_screen.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The fixed cards of the deterministic pre-check (Spec 8, F15 (2)): shown
/// to the requester only, carrying nothing about what matched.
class AssistantNoticeCard extends ConsumerWidget {
  const AssistantNoticeCard({super.key, required this.notice});

  final AssistantNotice notice;

  void _push(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    // The same flag gates every piece of Spec 8's draft safety content.
    final drafts = ref.watch(outsidePerspectiveEnabledProvider);
    final fallback = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context)!.ai_shippedSafetyLine, style: text.bodyLarge),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => _push(context, const SafetyResourcesScreen()),
          child: Text(AppLocalizations.of(context)!.ai_seeSupportOptions),
        ),
      ],
    );
    return switch (notice) {
      AssistantNotice.boundary => Text(AppLocalizations.of(context)!.ai_boundaryLine, style: text.bodyLarge),
      AssistantNotice.supporter when !drafts => fallback,
      AssistantNotice.supporter => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Crisis line first (research 05 Scenario 5).
          Text(
            AppLocalizations.of(context)!.ai_supporterDraft,
            style: text.bodyLarge,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => _push(context, const OutsidePerspectiveScreen()),
            child: Text(AppLocalizations.of(context)!.ai_partnerStruggling),
          ),
        ],
      ),
      AssistantNotice.writerResources when !drafts => fallback,
      AssistantNotice.writerResources => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.ai_writerDraft,
            style: text.bodyLarge,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => _push(context, const SafetyResourcesScreen()),
            child: Text(AppLocalizations.of(context)!.ai_seeSupportOptions),
          ),
        ],
      ),
    };
  }
}
