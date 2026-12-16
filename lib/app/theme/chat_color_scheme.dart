import 'package:flutter/material.dart';

/// Semantic colors for Attune's conversation surface.
///
/// Chat needs tighter coordination than the app-wide [ColorScheme] provides:
/// its wallpaper, sender and receiver bubbles are viewed as one composition.
/// Keeping those roles together prevents local color tweaks from breaking the
/// balance or text contrast elsewhere in the conversation.
@immutable
class ChatColorScheme extends ThemeExtension<ChatColorScheme> {
  const ChatColorScheme({
    required this.background,
    required this.backgroundAccent,
    required this.pattern,
    required this.patternOpacity,
    required this.senderBubble,
    required this.onSenderBubble,
    required this.receiverBubble,
    required this.onReceiverBubble,
    required this.metadata,
    required this.senderMetadata,
    required this.receiverMetadata,
    required this.senderReplySurface,
    required this.senderReplyAccent,
    required this.receiverReplySurface,
    required this.receiverReplyAccent,
    required this.voiceAccent,
    required this.relationshipAccent,
  });

  /// The chat's palette in use (owner 2026-12-10: our own, moving off the
  /// WhatsApp-like start). Switch both lines to try another; [startLight]
  /// and [startDark] are the original, kept to go back to.
  static const light = neutralLight;
  static const dark = neutralDark;

  /// The palettes to choose from, light and dark, by name.
  static const presets = <String, (ChatColorScheme, ChatColorScheme)>{
    'start': (startLight, startDark),
    'neutral': (neutralLight, neutralDark),
    'sage': (sageLight, sageDark),
    'blush': (blushLight, blushDark),
    'attune': (attuneLight, attuneDark),
    'apricot': (apricotLight, apricotDark),
  };

  /// Start (the first palette, kept to go back to). Attune Paper: a warm ivory conversation canvas with a clearly legible,
  /// quiet beige pattern and high-clarity message surfaces.
  static const startLight = ChatColorScheme(
    background: Color(0xFFF7F4EF),
    backgroundAccent: Color(0xFFA9D8BE),
    pattern: Color(0xFFE6DACA),
    patternOpacity: 1.0,
    senderBubble: Color(0xFFDCFFC2),
    onSenderBubble: Color(0xFF14200F),
    receiverBubble: Color(0xFFFFFEFC),
    onReceiverBubble: Color(0xFF171B19),
    metadata: Color(0xFF65736D),
    senderMetadata: Color(0xFF67A43E),
    receiverMetadata: Color(0xFF8B918E),
    senderReplySurface: Color(0xFFC9F3A8),
    senderReplyAccent: Color(0xFF58AE22),
    receiverReplySurface: Color(0xFFE8F2F9),
    receiverReplyAccent: Color(0xFF3C98D2),
    voiceAccent: Color(0xFF2296F3),
    relationshipAccent: Color(0xFFD83D79),
  );

  /// Neutral charcoal and silver linework with a green background accent.
  static const startDark = ChatColorScheme(
    background: Color(0xFF080808),
    backgroundAccent: Color(0xFF12372F),
    pattern: Color(0xFFD2DCF2), // Ramadan's dark tint, a little brighter (owner 2026-12-10)
    patternOpacity: 0.16,
    senderBubble: Color(0xFFDCFFC2),
    onSenderBubble: Color(0xFF14200F),
    receiverBubble: Color(0xFF303030),
    onReceiverBubble: Color(0xFFF0F4F2),
    metadata: Color(0xFF91A098),
    senderMetadata: Color(0xFF67A43E),
    receiverMetadata: Color(0xFF91A098),
    senderReplySurface: Color(0xFF0F4D3C),
    senderReplyAccent: Color(0xFFFF6F9E),
    receiverReplySurface: Color(0xFF35413D),
    receiverReplyAccent: Color(0xFFE2E4E3),
    voiceAccent: Color(0xFFB6FD9D),
    relationshipAccent: Color(0xFFFF6F9E),
  );

  /// Attune green (owner 2026-12-10): your bubble in the brand green with
  /// white text, a shade deeper than #4F9F3A so the text reads (4.5:1, #3F842E).
  static const attuneLight = ChatColorScheme(
    background: Color(0xFFF7F4EF),
    backgroundAccent: Color(0xFFA9D8BE),
    pattern: Color(0xFFE6DCCB),
    patternOpacity: 1.0,
    senderBubble: Color(0xFF3F842E),
    onSenderBubble: Color(0xFFFFFFFF),
    receiverBubble: Color(0xFFFFFEFC),
    onReceiverBubble: Color(0xFF171B19),
    metadata: Color(0xFF65736D),
    senderMetadata: Color(0xFFE3F0DC),
    receiverMetadata: Color(0xFF8B918E),
    senderReplySurface: Color(0xFF33702A),
    senderReplyAccent: Color(0xFFD6F5C6),
    receiverReplySurface: Color(0xFFEEF1EA),
    receiverReplyAccent: Color(0xFF40862F),
    voiceAccent: Color(0xFF4F9F3A),
    relationshipAccent: Color(0xFFD83D79),
  );

  /// Attune green, dark: the brand's deeper green, white text.
  static const attuneDark = ChatColorScheme(
    background: Color(0xFF080808),
    backgroundAccent: Color(0xFF12372F),
    pattern: Color(0xFFD2DCF2), // Ramadan's dark tint, a little brighter (owner 2026-12-10)
    patternOpacity: 0.16,
    senderBubble: Color(0xFF2F6F22),
    onSenderBubble: Color(0xFFFFFFFF),
    receiverBubble: Color(0xFF303030),
    onReceiverBubble: Color(0xFFF0F4F2),
    metadata: Color(0xFF91A098),
    senderMetadata: Color(0xFFCFE6C4),
    receiverMetadata: Color(0xFF91A098),
    senderReplySurface: Color(0xFF25591B),
    senderReplyAccent: Color(0xFFC9F0B5),
    receiverReplySurface: Color(0xFF35413D),
    receiverReplyAccent: Color(0xFFB6FD9D),
    voiceAccent: Color(0xFFB6FD9D),
    relationshipAccent: Color(0xFFFF6F9E),
  );

  /// Neutral (owner 2026-12-10): the start palette on the app's own
  /// neutral background (LightColors.neutral) with grey pattern lines (as
  /// visible as the beige were), the rest unchanged.
  static const neutralLight = ChatColorScheme(
    background: Color(0xFFF5F5F5),
    backgroundAccent: Color(0xFFA9D8BE),
    pattern: Color(0xFFDADADA),
    // The v2 pattern's bigger, bolder pieces read stronger: a touch softer.
    patternOpacity: 0.8,
    senderBubble: Color(0xFFDCFFC2),
    onSenderBubble: Color(0xFF14200F),
    receiverBubble: Color(0xFFFFFEFC),
    onReceiverBubble: Color(0xFF171B19),
    metadata: Color(0xFF65736D),
    senderMetadata: Color(0xFF67A43E),
    receiverMetadata: Color(0xFF8B918E),
    senderReplySurface: Color(0xFFC9F3A8),
    senderReplyAccent: Color(0xFF58AE22),
    receiverReplySurface: Color(0xFFE8F2F9),
    receiverReplyAccent: Color(0xFF3C98D2),
    voiceAccent: Color(0xFF2296F3),
    relationshipAccent: Color(0xFFD83D79),
  );

  /// Neutral, dark: on DarkColors.neutral.
  static const neutralDark = ChatColorScheme(
    // The app's own black, DarkColors.background (owner 2026-12-11, after
    // trying greenish, pure black and dark greens).
    background: Color(0xFF121212),
    // No green gradient (owner 2026-12-10): the accent is the
    // background itself, so dark mode is one flat colour.
    backgroundAccent: Color(0xFF121212),
    // The neutral pattern colour (owner 2026-12-11, after trying Ramadan's
    // tint, greys, gold and green).
    pattern: Color(0xFFE5E5E5),
    // Owner 2026-12-11: 0.16, 0.10, 0.16, 0.12, then down to 0.08.
    patternOpacity: 0.08,
    senderBubble: Color(0xFFDCFFC2),
    onSenderBubble: Color(0xFF14200F),
    receiverBubble: Color(0xFF303030),
    onReceiverBubble: Color(0xFFF0F4F2),
    metadata: Color(0xFF91A098),
    senderMetadata: Color(0xFF67A43E),
    receiverMetadata: Color(0xFF91A098),
    senderReplySurface: Color(0xFF0F4D3C),
    senderReplyAccent: Color(0xFFFF6F9E),
    receiverReplySurface: Color(0xFF35413D),
    receiverReplyAccent: Color(0xFFE2E4E3),
    voiceAccent: Color(0xFFB6FD9D),
    relationshipAccent: Color(0xFFFF6F9E),
  );

  /// Sage: warm paper, a soft grey-green bubble of Attune's own green.
  static const sageLight = ChatColorScheme(
    background: Color(0xFFF6F2EA),
    backgroundAccent: Color(0xFFC9DDBD),
    pattern: Color(0xFFE6DCCB),
    patternOpacity: 1.0,
    senderBubble: Color(0xFFDCEBCF),
    onSenderBubble: Color(0xFF18240F),
    receiverBubble: Color(0xFFFFFEFB),
    onReceiverBubble: Color(0xFF1A1C19),
    metadata: Color(0xFF6E7468),
    senderMetadata: Color(0xFF4F7A3D),
    receiverMetadata: Color(0xFF8C918A),
    senderReplySurface: Color(0xFFCCE0BC),
    senderReplyAccent: Color(0xFF5E8F48),
    receiverReplySurface: Color(0xFFEEF1EA),
    receiverReplyAccent: Color(0xFF6F8F5E),
    voiceAccent: Color(0xFF5E8F48),
    relationshipAccent: Color(0xFFD83D79),
  );

  /// Sage, dark: a deep forest bubble.
  static const sageDark = ChatColorScheme(
    background: Color(0xFF0A0B0A),
    backgroundAccent: Color(0xFF1C2E22),
    pattern: Color(0xFFD2DCF2), // Ramadan's dark tint, a little brighter (owner 2026-12-10)
    patternOpacity: 0.14,
    senderBubble: Color(0xFF2C4A33),
    onSenderBubble: Color(0xFFEAF3E5),
    receiverBubble: Color(0xFF2B2D2B),
    onReceiverBubble: Color(0xFFEEF1EC),
    metadata: Color(0xFF939C93),
    senderMetadata: Color(0xFFA9C99A),
    receiverMetadata: Color(0xFF939C93),
    senderReplySurface: Color(0xFF233B29),
    senderReplyAccent: Color(0xFFB6D9A2),
    receiverReplySurface: Color(0xFF363A36),
    receiverReplyAccent: Color(0xFFC9D6C1),
    voiceAccent: Color(0xFFB6D9A2),
    relationshipAccent: Color(0xFFFF6F9E),
  );

  /// Blush: warm paper, a soft pink bubble from the relationship pink.
  static const blushLight = ChatColorScheme(
    background: Color(0xFFF8F3EF),
    backgroundAccent: Color(0xFFEBC9D2),
    pattern: Color(0xFFEADCD3),
    patternOpacity: 1.0,
    senderBubble: Color(0xFFFBE3E8),
    onSenderBubble: Color(0xFF2B151B),
    receiverBubble: Color(0xFFFFFEFC),
    onReceiverBubble: Color(0xFF1C1A1B),
    metadata: Color(0xFF7A6E72),
    senderMetadata: Color(0xFFA2506A),
    receiverMetadata: Color(0xFF8F8A8C),
    senderReplySurface: Color(0xFFF5CFD8),
    senderReplyAccent: Color(0xFFC9507A),
    receiverReplySurface: Color(0xFFF1ECEE),
    receiverReplyAccent: Color(0xFFA0697C),
    voiceAccent: Color(0xFFC9507A),
    relationshipAccent: Color(0xFFD83D79),
  );

  /// Blush, dark: a deep rose bubble.
  static const blushDark = ChatColorScheme(
    background: Color(0xFF0B0A0A),
    backgroundAccent: Color(0xFF341C25),
    pattern: Color(0xFFD2DCF2), // Ramadan's dark tint, a little brighter (owner 2026-12-10)
    patternOpacity: 0.14,
    senderBubble: Color(0xFF4A2633),
    onSenderBubble: Color(0xFFFBEAF0),
    receiverBubble: Color(0xFF2D2A2B),
    onReceiverBubble: Color(0xFFF1EDEE),
    metadata: Color(0xFF9E9397),
    senderMetadata: Color(0xFFE7A9BD),
    receiverMetadata: Color(0xFF9E9397),
    senderReplySurface: Color(0xFF3A1E29),
    senderReplyAccent: Color(0xFFFF9BB9),
    receiverReplySurface: Color(0xFF3A3537),
    receiverReplyAccent: Color(0xFFE2D5DA),
    voiceAccent: Color(0xFFFF9BB9),
    relationshipAccent: Color(0xFFFF6F9E),
  );

  /// Apricot: warm paper, a soft peach bubble.
  static const apricotLight = ChatColorScheme(
    background: Color(0xFFF8F2EA),
    backgroundAccent: Color(0xFFEED3B5),
    pattern: Color(0xFFEADBC8),
    patternOpacity: 1.0,
    senderBubble: Color(0xFFFDE5CC),
    onSenderBubble: Color(0xFF2A1B0D),
    receiverBubble: Color(0xFFFFFEFB),
    onReceiverBubble: Color(0xFF1C1A17),
    metadata: Color(0xFF7A7066),
    senderMetadata: Color(0xFF9A6630),
    receiverMetadata: Color(0xFF8F8A84),
    senderReplySurface: Color(0xFFF7D4AF),
    senderReplyAccent: Color(0xFFC77D30),
    receiverReplySurface: Color(0xFFF2EEE8),
    receiverReplyAccent: Color(0xFF9C7A55),
    voiceAccent: Color(0xFFC77D30),
    relationshipAccent: Color(0xFFD83D79),
  );

  /// Apricot, dark: a deep amber bubble.
  static const apricotDark = ChatColorScheme(
    background: Color(0xFF0B0A09),
    backgroundAccent: Color(0xFF33261A),
    pattern: Color(0xFFD2DCF2), // Ramadan's dark tint, a little brighter (owner 2026-12-10)
    patternOpacity: 0.14,
    senderBubble: Color(0xFF4A3522),
    onSenderBubble: Color(0xFFFBEFE3),
    receiverBubble: Color(0xFF2D2B29),
    onReceiverBubble: Color(0xFFF1EEEA),
    metadata: Color(0xFF9E968D),
    senderMetadata: Color(0xFFE8BE8C),
    receiverMetadata: Color(0xFF9E968D),
    senderReplySurface: Color(0xFF3B2A1A),
    senderReplyAccent: Color(0xFFF5B977),
    receiverReplySurface: Color(0xFF3A3632),
    receiverReplyAccent: Color(0xFFE2D8CC),
    voiceAccent: Color(0xFFF5B977),
    relationshipAccent: Color(0xFFFF6F9E),
  );

  final Color background;
  final Color backgroundAccent;
  final Color pattern;
  final double patternOpacity;
  final Color senderBubble;
  final Color onSenderBubble;
  final Color receiverBubble;
  final Color onReceiverBubble;
  final Color metadata;
  final Color senderMetadata;
  final Color receiverMetadata;
  final Color senderReplySurface;
  final Color senderReplyAccent;
  final Color receiverReplySurface;
  final Color receiverReplyAccent;
  final Color voiceAccent;
  final Color relationshipAccent;

  @override
  ChatColorScheme copyWith({
    Color? background,
    Color? backgroundAccent,
    Color? pattern,
    double? patternOpacity,
    Color? senderBubble,
    Color? onSenderBubble,
    Color? receiverBubble,
    Color? onReceiverBubble,
    Color? metadata,
    Color? senderMetadata,
    Color? receiverMetadata,
    Color? senderReplySurface,
    Color? senderReplyAccent,
    Color? receiverReplySurface,
    Color? receiverReplyAccent,
    Color? voiceAccent,
    Color? relationshipAccent,
  }) {
    return ChatColorScheme(
      background: background ?? this.background,
      backgroundAccent: backgroundAccent ?? this.backgroundAccent,
      pattern: pattern ?? this.pattern,
      patternOpacity: patternOpacity ?? this.patternOpacity,
      senderBubble: senderBubble ?? this.senderBubble,
      onSenderBubble: onSenderBubble ?? this.onSenderBubble,
      receiverBubble: receiverBubble ?? this.receiverBubble,
      onReceiverBubble: onReceiverBubble ?? this.onReceiverBubble,
      metadata: metadata ?? this.metadata,
      senderMetadata: senderMetadata ?? this.senderMetadata,
      receiverMetadata: receiverMetadata ?? this.receiverMetadata,
      senderReplySurface: senderReplySurface ?? this.senderReplySurface,
      senderReplyAccent: senderReplyAccent ?? this.senderReplyAccent,
      receiverReplySurface: receiverReplySurface ?? this.receiverReplySurface,
      receiverReplyAccent: receiverReplyAccent ?? this.receiverReplyAccent,
      voiceAccent: voiceAccent ?? this.voiceAccent,
      relationshipAccent: relationshipAccent ?? this.relationshipAccent,
    );
  }

  @override
  ChatColorScheme lerp(covariant ChatColorScheme? other, double t) {
    if (other == null) return this;

    return ChatColorScheme(
      background: Color.lerp(background, other.background, t)!,
      backgroundAccent:
          Color.lerp(backgroundAccent, other.backgroundAccent, t)!,
      pattern: Color.lerp(pattern, other.pattern, t)!,
      patternOpacity:
          patternOpacity + (other.patternOpacity - patternOpacity) * t,
      senderBubble: Color.lerp(senderBubble, other.senderBubble, t)!,
      onSenderBubble: Color.lerp(onSenderBubble, other.onSenderBubble, t)!,
      receiverBubble: Color.lerp(receiverBubble, other.receiverBubble, t)!,
      onReceiverBubble:
          Color.lerp(onReceiverBubble, other.onReceiverBubble, t)!,
      metadata: Color.lerp(metadata, other.metadata, t)!,
      senderMetadata: Color.lerp(senderMetadata, other.senderMetadata, t)!,
      receiverMetadata:
          Color.lerp(receiverMetadata, other.receiverMetadata, t)!,
      senderReplySurface:
          Color.lerp(senderReplySurface, other.senderReplySurface, t)!,
      senderReplyAccent:
          Color.lerp(senderReplyAccent, other.senderReplyAccent, t)!,
      receiverReplySurface:
          Color.lerp(receiverReplySurface, other.receiverReplySurface, t)!,
      receiverReplyAccent:
          Color.lerp(receiverReplyAccent, other.receiverReplyAccent, t)!,
      voiceAccent: Color.lerp(voiceAccent, other.voiceAccent, t)!,
      relationshipAccent:
          Color.lerp(relationshipAccent, other.relationshipAccent, t)!,
    );
  }
}

extension ChatThemeDataExtension on ThemeData {
  /// Shared floating header/composer surface, matching incoming dark bubbles.
  Color get chatControlSurface => brightness == Brightness.dark
      ? chatColors.receiverBubble
      : colorScheme.surface.withValues(alpha: 0.94);

  ChatColorScheme get chatColors =>
      extension<ChatColorScheme>() ??
      (brightness == Brightness.dark
          ? ChatColorScheme.dark
          : ChatColorScheme.light);
}
