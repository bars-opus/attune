// lib/features/pulse/domain/pulse_dimensions.dart
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// One shared Pulse dimension (PULSE.md §4.1 as amended by §11, Spec 1a).
@immutable
class PulseDimension {
  const PulseDimension({
    required this.label,
    required this.key,
    required this.weight,
  });

  /// The map key the screen and charts use (English, never shown: use
  /// [PulseDimensionText.labelFor] for the words a person reads).
  final String label;

  /// The `pulse_scores` column / `delta_vs_previous` key.
  final String key;

  /// Raw weight (22/22/20/18); normalised against [sharedPulseWeightTotal].
  final int weight;
}

/// The four dimensions both partners see. Emotional safety is deliberately
/// absent: it is computed per partner and shown only to its author.
const sharedPulseDimensions = <PulseDimension>[
  PulseDimension(
    label: 'Communication', // i18n-ignore
    key: 'communication',
    weight: 22,
  ),
  PulseDimension(
    label: 'Connection', // i18n-ignore
    key: 'connection',
    weight: 22,
  ),
  PulseDimension(
    label: 'Conflict Health', // i18n-ignore
    key: 'conflict_health',
    weight: 20,
  ),
  PulseDimension(
    label: 'Alignment', // i18n-ignore
    key: 'alignment',
    weight: 18,
  ),
];

const sharedPulseWeightTotal = 82;

int sharedWeightPercent(PulseDimension d) =>
    (d.weight * 100 / sharedPulseWeightTotal).round();

String sharedWeightLine(AppLocalizations loc, PulseDimension d) =>
    loc.pulse_weightLine(sharedWeightPercent(d));

/// The words for a dimension, from the language files.
extension PulseDimensionText on PulseDimension {
  String labelFor(AppLocalizations loc) => switch (key) {
    'communication' => loc.pulse_dimCommunication,
    'connection' => loc.pulse_dimConnection,
    'conflict_health' => loc.pulse_dimConflictHealth,
    _ => loc.pulse_dimAlignment,
  };

  String shortLabelFor(AppLocalizations loc) => switch (key) {
    'communication' => loc.pulse_dimCommunicationShort,
    'connection' => loc.pulse_dimConnectionShort,
    'conflict_health' => loc.pulse_dimConflictHealthShort,
    _ => loc.pulse_dimAlignmentShort,
  };

  String descriptionFor(AppLocalizations loc) => switch (key) {
    'communication' => loc.pulse_dimCommunicationDesc,
    'connection' => loc.pulse_dimConnectionDesc,
    'conflict_health' => loc.pulse_dimConflictHealthDesc,
    _ => loc.pulse_dimAlignmentDesc,
  };
}

PulseDimension? pulseDimensionByLabel(String label) {
  for (final d in sharedPulseDimensions) {
    if (d.label == label) return d;
  }
  return null;
}
