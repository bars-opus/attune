import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/providers/chat_pattern_providers.dart';
import 'package:attune/features/chat/presentation/widgets/chat_date_chip.dart';
import 'package:attune/features/couple_profile/presentation/screens/together_since_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The small line a day pattern brings ("Happy anniversary 💛"), in the
/// chat's own date pill (seasonal chat patterns, owner 2026-12-09). It
/// shows on the first visit of each day of the occasion (owner 2026-12-10:
/// Christmas greets on the 24th, 25th and 26th), on this phone, whatever
/// the background: Plain or your photo greets too (owner 2026-12-10). The anniversary and
/// milestone ones ("Day 1,000 together") open your time together (owner
/// 2026-12-11: what appears in the chat opens what it is about).
const _kGreetedPrefix = 'chat_pattern_greeted_';

/// Forgets which greetings this phone has shown (an ended or changed shared
/// space): the records name the couple's days, so they don't outlive it.
Future<void> clearChatPatternGreetings() async {
  final prefs = await SharedPreferences.getInstance();
  for (final key in prefs.getKeys().toList()) {
    if (key.startsWith(_kGreetedPrefix)) await prefs.remove(key);
  }
}

class ChatPatternGreeting extends ConsumerStatefulWidget {
  const ChatPatternGreeting({
    super.key,
    required this.choice,
    required this.relationshipId,
    this.onFirstShown,
  });

  final ChatPatternChoice choice;
  final String relationshipId;

  /// The first visit on each day of the occasion, just as its greeting
  /// shows (the chat plays the day's welcome then, owner 2026-12-10).
  final VoidCallback? onFirstShown;

  @override
  ConsumerState<ChatPatternGreeting> createState() =>
      _ChatPatternGreetingState();
}

class _ChatPatternGreetingState extends ConsumerState<ChatPatternGreeting> {
  /// The occasion already decided on, and whether its greeting shows.
  String? _decidedFor;
  bool _show = false;

  SharedPreferences? get _prefs {
    try {
      return ref.read(sharedPreferencesProvider);
    } catch (_) {
      return null; // No stored preferences: shown once per visit.
    }
  }

  void _decide() {
    final choice = widget.choice;
    final today = ref.read(chatPatternClockProvider)();
    final day =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';
    final decision = '${choice.windowId}_$day';
    if (_decidedFor == decision) return;
    _decidedFor = decision;
    _show = false;
    if (choice.greeting == null) return;
    // Per relationship (a new couple's day 90 is their own), and per day:
    // each morning of a longer season greets again.
    final key = '$_kGreetedPrefix${widget.relationshipId}_$decision';
    final prefs = _prefs;
    if (prefs?.getBool(key) ?? false) return;
    _show = true;
    // Recorded after this frame, not while building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      prefs?.setBool(key, true);
      if (mounted) widget.onFirstShown?.call();
    });
  }

  void _openTogether() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder:
          (_) => TogetherSinceScreen(relationshipId: widget.relationshipId),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // It arrives once the day is known: the list below eases down rather
    // than jumping (at once with reduce motion).
    return AnimatedSize(
      duration:
          MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: _content(context),
    );
  }

  Widget _content(BuildContext context) {
    // Every background gets the day's greeting and moment (owner
    // 2026-12-10): only the pattern itself needs the pattern on.
    _decide();
    if (!_show) return const SizedBox.shrink();

    final label =
        widget.choice.greetingText(AppLocalizations.of(context)!) ??
        widget.choice.greeting!;
    final opensTogether =
        widget.choice.key == ChatPatternKey.anniversary ||
        widget.choice.key == ChatPatternKey.milestone;
    // Read without the emoji, and announced as it arrives.
    Widget chip = Semantics(
      liveRegion: true,
      button: opensTogether,
      label: label.replaceAll('💛', '').trim(),
      hint: opensTogether ? AppLocalizations.of(context)!.chat_greetingOpensTogether : null,
      excludeSemantics: true,
      child: ChatDateChip(label: label),
    );
    if (opensTogether) {
      chip = Semantics(
        container: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: _openTogether,
            child: chip,
          ),
        ),
      );
    }
    chip = Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(child: chip),
    );
    if (MediaQuery.disableAnimationsOf(context)) return chip;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
      builder:
          (_, t, child) =>
              FadeTransition(opacity: AlwaysStoppedAnimation(t), child: child),
      child: chip,
    );
  }
}
