import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:flutter/foundation.dart' show ValueChanged;

/// The app's one touch for choosing (owner 2026-12-02): a light tap when a
/// radio, a tick box or a choice chip changes, everywhere. The app's own
/// [Haptics] (its light tap), for the places that can't read
/// [hapticsProvider].
void selectionHaptic() => const SystemHaptics().light();

/// [onChanged] with [selectionHaptic] first; null stays null (a disabled
/// control stays disabled).
ValueChanged<T>? withSelectionHaptic<T>(ValueChanged<T>? onChanged) =>
    onChanged == null
        ? null
        : (value) {
          selectionHaptic();
          onChanged(value);
        };
