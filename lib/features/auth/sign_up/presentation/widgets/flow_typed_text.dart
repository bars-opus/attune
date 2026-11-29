import 'package:attune/features/auth/sign_up/presentation/widgets/flow_flight.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

/// Text that types itself in once, on first build (owner 2026-11-27: the
/// Welcome question). Attune's own voice, not an AI speaking.
///
/// The whole text is laid out from the first frame (the untyped part is
/// transparent), so nothing reflows as it types. Screen readers get the
/// full text at once; with reduce motion on it simply appears.
class FlowTypedText extends StatefulWidget {
  const FlowTypedText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.duration,
    this.lead,
    this.leadFlightTag,
  });

  /// The [lead] arrives by flight from the step before (A1's name, owner
  /// 2026-11-28): while words fly to this tag the lead waits hidden, and
  /// the rest types once it has landed. With nothing in flight the lead
  /// rises in as usual.
  final Object? leadFlightTag;

  final String text;

  /// The start of [text], shown first in the app's green, rising a few
  /// points into place, then the rest types in after it (A2's name, owner
  /// 2026-11-28). Null: all of [text] types.
  final String? lead;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// How long the whole text takes to type. Null: paced by its length, so
  /// a long title types as visibly as a short one (owner 2026-11-28).
  final Duration? duration;

  /// Each character's share when [duration] is null, and the bounds of the
  /// whole.
  static const Duration perCharacter = Duration(milliseconds: 50);
  static const Duration shortest = Duration(milliseconds: 800);
  static const Duration longest = Duration(milliseconds: 2600);

  @override
  State<FlowTypedText> createState() => _FlowTypedTextState();
}

class _FlowTypedTextState extends State<FlowTypedText>
    with SingleTickerProviderStateMixin {
  /// The lead's own entrance, before the typing.
  static const _leadIn = Duration(milliseconds: 350);

  String? get _lead {
    final lead = widget.lead;
    return lead != null && lead.isNotEmpty && widget.text.startsWith(lead)
        ? lead
        : null;
  }

  /// The typing itself, then the lead's entrance before it when there is
  /// a lead.
  Duration get _total {
    final lead = _lead;
    final typed =
        lead == null ? widget.text : widget.text.substring(lead.length);
    final paced = FlowTypedText.perCharacter * typed.characters.length;
    final typing =
        widget.duration ??
        (paced < FlowTypedText.shortest
            ? FlowTypedText.shortest
            : paced > FlowTypedText.longest
            ? FlowTypedText.longest
            : paced);
    return typing + (lead == null ? Duration.zero : _leadIn);
  }

  late final AnimationController _typing = AnimationController(
    vsync: this,
    duration: _total,
  );
  bool _started = false;
  ValueListenable<FlowFlightState>? _flight;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _typing.value = 1;
      return;
    }
    final tag = widget.leadFlightTag;
    if (_lead != null && tag != null && FlowFlights.isPending(tag)) {
      _flight = FlowFlights.state(tag)..addListener(_landed);
      return;
    }
    _typing.forward();
  }

  @override
  void didUpdateWidget(FlowTypedText old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text || _flight != null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _typing.value = 1;
      return;
    }
    // New words (A2's question turning into "Harold, 30 yrs", owner
    // 2026-11-28): the lead stays put, the rest types again.
    final lead = _lead;
    // The new words set their own pace.
    _typing.duration = _total;
    final total = _typing.duration!.inMilliseconds;
    _typing.value =
        lead != null && lead == old.lead && old.text.startsWith(lead)
            ? _leadIn.inMilliseconds / total
            : 0;
    _typing.forward();
  }

  /// The lead has landed in its place: it shows at once, the rest types.
  void _landed() {
    if ((_flight?.value ?? FlowFlightState.armed) != FlowFlightState.idle) {
      return;
    }
    _flight?.removeListener(_landed);
    _flight = null;
    if (!mounted) return;
    _typing.value = _leadIn.inMilliseconds / _typing.duration!.inMilliseconds;
    _typing.forward();
  }

  @override
  void dispose() {
    _flight?.removeListener(_landed);
    _typing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(widget.style);
    final characters = widget.text.characters;
    return Semantics(
      label: widget.text,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _typing,
          builder: (context, _) {
            final lead = _lead;
            if (lead == null) {
              final shown = (characters.length * _typing.value).round();
              return Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: characters.take(shown).toString()),
                    TextSpan(
                      text: characters.skip(shown).toString(),
                      style: const TextStyle(color: Colors.transparent),
                    ),
                  ],
                ),
                style: style,
                textAlign: widget.textAlign,
              );
            }
            // The lead rises in over its share of the time, then the rest
            // types. The whole line is laid out from the start, so nothing
            // reflows.
            final total = _typing.duration!.inMilliseconds;
            final leadShare = _leadIn.inMilliseconds / total;
            final t = _typing.value;
            final leadT = Curves.easeOutCubic.transform(
              (t / leadShare).clamp(0.0, 1.0),
            );
            final restT = ((t - leadShare) / (1 - leadShare)).clamp(0.0, 1.0);
            final rest = widget.text.substring(lead.length).characters;
            final shown = (rest.length * restT).round();
            final green = Theme.of(context).colorScheme.primary;
            return Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    // Outside the rise, so a flight lands where the lead
                    // finally sits.
                    child: _leadTarget(
                      style.copyWith(color: green),
                      Opacity(
                        opacity: leadT,
                        child: Transform.translate(
                          offset: Offset(0, 12 * (1 - leadT)),
                          child: Text(
                            lead,
                            style: style.copyWith(color: green),
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextSpan(text: rest.take(shown).toString()),
                  TextSpan(
                    text: rest.skip(shown).toString(),
                    style: const TextStyle(color: Colors.transparent),
                  ),
                ],
              ),
              style: style,
              textAlign: widget.textAlign,
            );
          },
        ),
      ),
    );
  }
}

extension on _FlowTypedTextState {
  Widget _leadTarget(TextStyle style, Widget child) {
    final tag = widget.leadFlightTag;
    if (tag == null) return child;
    return FlowFlightTarget(tag: tag, style: style, child: child);
  }
}
