import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/auth/sign_up/domain/country_names.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/path_cards.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/submit_once.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// A6 · What brings you to Attune? (Spec 1 §3.7): three equal cards,
/// nothing preselected, a radio group; Continue once one is chosen.
class PathStep extends StatefulWidget {
  const PathStep({
    super.key,
    required this.onContinue,
    this.ownCountry,
    this.openCountries = const [],
    this.onAlreadyInvited,
    this.errorText,
  });

  /// The chosen path. The step stays busy until it has finished.
  final FutureOr<void> Function(AppPath path) onContinue;

  /// ISO 3166-1 alpha-2 of the person's own number, when known.
  final String? ownCountry;

  /// config.dating_open_countries (the D15 seam); empty when never read.
  final List<String> openCountries;

  /// "My partner already invited me" (RI-2).
  final VoidCallback? onAlreadyInvited;

  /// Shown under the cards and read out (e.g. Dating chosen offline).
  final String? errorText;

  @override
  State<PathStep> createState() => _PathStepState();
}

class _PathStepState extends State<PathStep> with SubmitOnce {
  AppPath? _selected;

  @override
  void didUpdateWidget(covariant PathStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    final error = widget.errorText;
    if (error != null && error != oldWidget.errorText) {
      SemanticsService.announce(error, Directionality.of(context));
    }
  }

  void _continue() {
    final path = _selected;
    if (path == null || submitting) return;
    submitOnce(() => widget.onContinue(path));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final own = widget.ownCountry;
    final notOpenHere =
        own != null &&
        widget.openCountries.isNotEmpty &&
        !widget.openCountries.contains(own);
    final error = widget.errorText;

    return FlowFrame(
      title: loc.flow_pathTitle,
      // Welcome's own layout (owner 2026-11-30).
      centered: true,
      typeTitle: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PathCards(
            selected: _selected,
            onPick: (path) => setState(() => _selected = path),
            notes: {
              if (notOpenHere)
                AppPath.dating: loc.flow_pathNotOpen(
                  countryNameFor(
                    own,
                    special: {
                      'GB': loc.flow_countryUk,
                      'US': loc.flow_countryUs,
                    },
                  ),
                ),
            },
          ),
          if (error != null) ...[
            const SizedBox(height: Spacing.sm),
            FlowErrorLine(
              text: error,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
          const SizedBox(height: Spacing.md),
          Text(
            loc.flow_pathFooter,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (widget.onAlreadyInvited != null) ...[
            const SizedBox(height: Spacing.sm),
            FlowTextLink(
              label: loc.flow_pathAlreadyInvited,
              onPressed: widget.onAlreadyInvited!,
            ),
          ],
        ],
      ),
      actions: [
        FlowPrimaryButton(
          label: loc.flow_continue,
          busy: submitting,
          onPressed: _selected == null ? null : _continue,
        ),
      ],
    );
  }
}
