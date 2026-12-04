/// The phone's notifications prompt, asked from a screen whose only content
/// is that question (sign-up's and sign-in's notifications screen, a
/// feature's "turn on notifications") (owner 2026-12-02).
///
/// While it is up, iOS reports Attune as inactive. The privacy cover
/// ([AppPrivacyCover]) hides the app on inactive, so the prompt sat on a
/// blank page instead of over the screen that asked. Wrapping the request
/// here keeps that screen behind it.
///
/// Only for a screen with nothing private on it: once Attune is in the
/// background no frame can be drawn, so a screen left uncovered here could
/// be in the app-switcher snapshot. The microphone, location and calendar
/// prompts (asked over a chat or the map) keep the cover.
abstract final class SystemPrompt {
  static int _open = 0;

  /// A prompt Attune asked for is on screen now.
  static bool get showing => _open > 0;

  /// Runs [ask], the request that shows the phone's prompt.
  static Future<T> during<T>(Future<T> Function() ask) async {
    _open++;
    try {
      return await ask();
    } finally {
      _open--;
    }
  }
}
