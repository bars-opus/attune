// Dictation (speech to text in place): the mic at the end of a text field
// (plan docs/superpowers/plans/2026-12-03-dictation.md, Tasks 9 and 13).
// One place for AppTextFormField(dictation: true) and the raw title and
// "Add item" fields, so every field's mic looks, sizes and fades the same.
import 'package:attune/core/dictation/dictation_providers.dart';
import 'package:attune/core/dictation/dictation_session.dart';
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/dictation/widgets/dictation_mic_button.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The mic in a field's trailing place, or (with no [target], while the
/// flag is read for the first time) that 48dp place kept empty. The mic
/// fades in within the same place, so the text never moves.
class DictationFieldMic extends StatelessWidget {
  const DictationFieldMic({super.key, this.target, this.enabled = true});

  /// Null: only the mic's place is kept.
  final DictationTarget? target;

  /// False: shown greyed (a read-only or disabled field).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = target;
    return AnimatedSwitcher(
      duration: reduceMotionOf(context) ? Duration.zero : kDictationMorphDuration,
      // Named for screen readers from its first frame, faded or not.
      transitionBuilder:
          (child, animation) => FadeTransition(
            opacity: animation,
            alwaysIncludeSemantics: true,
            child: child,
          ),
      child:
          t == null
              ? const SizedBox.square(dimension: kMinInteractiveDimension)
              : DictationMicButton(target: t, enabled: enabled),
    );
  }
}

/// A raw field's suffix: the mic while dictation is offered, its kept place
/// while the flag is first read, and nothing otherwise (no reserved space).
Widget? dictationFieldSuffix(
  WidgetRef ref,
  DictationTarget target, {
  bool enabled = true,
}) {
  if (ref.watch(dictationMicShownProvider)) {
    return DictationFieldMic(target: target, enabled: enabled);
  }
  if (ref.watch(dictationMicPendingProvider)) return const DictationFieldMic();
  return null;
}

/// Keeps words being heard at the end of a one-line field in view: the
/// caret sits before them, so the field wouldn't scroll there by itself.
/// Call from a listener on [c].
void followDictatedWords(
  BuildContext context,
  DictationTextEditingController c,
  ScrollController scroll,
) {
  if (!c.dictationPreviewAtEnd) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted || !scroll.hasClients) return;
    final end = scroll.position.maxScrollExtent;
    if (scroll.position.pixels == end) return;
    if (reduceMotionOf(context)) {
      scroll.jumpTo(end);
    } else {
      scroll.animateTo(end, duration: kDictationLevelResponse, curve: Curves.easeOut);
    }
  });
}
