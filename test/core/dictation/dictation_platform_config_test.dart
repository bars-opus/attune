// Dictation (plan 2026-12-03, Task 1): the package pin and the platform
// entries the recogniser needs, read from the files like
// test/core/android_manifest_test.dart does.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('speech_to_text is pinned to 7.4.0 (7.5+ needs Flutter 3.44)', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      RegExp(
        r'^\s+speech_to_text: 7\.4\.0\s*$',
        multiLine: true,
      ).hasMatch(pubspec),
      isTrue,
    );
  });

  test(
    'iOS explains speech recognition and the microphone mentions dictation',
    () {
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, contains('<key>NSSpeechRecognitionUsageDescription</key>'));
      final mic =
          RegExp(
            r'<key>NSMicrophoneUsageDescription</key>\s*<string>([^<]+)</string>',
          ).firstMatch(plist)!.group(1)!;
      expect(mic, contains('voice messages'));
      expect(mic, contains('dictate'));
    },
  );

  test('permission_handler may ask for speech recognition on iOS', () {
    expect(
      File('ios/Podfile').readAsStringSync(),
      contains("'PERMISSION_SPEECH_RECOGNIZER=1'"),
    );
  });

  test("Android 11+ can see the phone's speech service", () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android.permission.RECORD_AUDIO'));
    expect(
      manifest,
      contains('<action android:name="android.speech.RecognitionService" />'),
    );
  });
}
