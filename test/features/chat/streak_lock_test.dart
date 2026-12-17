import 'dart:io';

import 'package:attune/features/chat/presentation/widgets/streak_lock_hint.dart';
import 'package:flutter/material.dart';
import 'package:attune/features/chat/presentation/widgets/voice_lock_pill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(backgroundColor: Colors.black, body: Center(child: child)),
);

void main() {
  group('the lock hint', () {
    testWidgets('the pill rises into place from the ring', (tester) async {
      // Matches the voice recorder's entrance: the pill slides up out of
      // the record button rather than appearing where it lands.
      //
      // Asserted by position mid-flight against its resting place, not by
      // finding a ShakeTransition -- one wired horizontally, or with a
      // zero offset, would satisfy a type check while animating nothing.
      await tester.pumpWidget(_wrap(const StreakLockHint(dragProgress: 0)));

      await tester.pump(const Duration(milliseconds: 16));
      final early = tester.getCenter(find.byType(VoiceLockPill));

      await tester.pump(const Duration(milliseconds: 1200));
      final rest = tester.getCenter(find.byType(VoiceLockPill));

      expect(
        early.dy,
        greaterThan(rest.dy + 20),
        reason: 'pill must travel upward: $early -> $rest',
      );
      expect(
        (early.dx - rest.dx).abs(),
        lessThan(1.0),
        reason: 'the rise is vertical only',
      );
    });

    testWidgets('the entrance replays on a second hold', (tester) async {
      // ShakeTransition wraps TweenAnimationBuilder, which animates from
      // its begin value only on first build. The streak screen mounts this
      // hint conditionally, so a reused element would animate once and
      // never again -- the failure the streak uptick already had once.
      Future<double> travel() async {
        await tester.pumpWidget(_wrap(const StreakLockHint(dragProgress: 0)));
        await tester.pump(const Duration(milliseconds: 16));
        final early = tester.getCenter(find.byType(VoiceLockPill)).dy;
        await tester.pump(const Duration(milliseconds: 1200));
        final rest = tester.getCenter(find.byType(VoiceLockPill)).dy;
        // Unmount, as the screen does when the finger lifts.
        await tester.pumpWidget(_wrap(const SizedBox()));
        await tester.pump(const Duration(milliseconds: 100));
        return early - rest;
      }

      expect(await travel(), greaterThan(20));
      expect(
        await travel(),
        greaterThan(20),
        reason: 'the second hold did not animate',
      );
    });

    testWidgets('the padlock is the voice recorder\'s pill', (tester) async {
      // The same gesture in two features should present the same target:
      // a white pill with the padlock over a chevron, not a dark disc with
      // a bare padlock.
      await tester.pumpWidget(_wrap(const StreakLockHint(dragProgress: 0)));

      expect(find.byType(VoiceLockPill), findsOneWidget);
      expect(
        find.byKey(const ValueKey('voice-lock-chevron')),
        findsOneWidget,
        reason: 'the arrow below the padlock is what points the gesture',
      );
      // The one-time teach caption is the streak's own and stays.
      expect(find.byKey(const ValueKey('streak-lock-caption')), findsOneWidget);
    });

    testWidgets('shows a padlock and the swipe instruction', (tester) async {
      await tester.pumpWidget(_wrap(const StreakLockHint(dragProgress: 0)));
      await tester.pump();

      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      expect(find.text('Swipe up to record hands-free'), findsOneWidget);
    });

    testWidgets('the caption fades out but the padlock stays', (tester) async {
      // The instruction is a one-time teach; the padlock is the target the
      // finger is travelling towards and must survive the whole drag.
      await tester.pumpWidget(_wrap(const StreakLockHint(dragProgress: 0)));
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

      final caption = tester.widget<AnimatedOpacity>(
        find.byKey(const ValueKey('streak-lock-caption')),
      );
      expect(caption.opacity, 0);
    });

    testWidgets('the padlock rises and tightens as the drag progresses', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const StreakLockHint(dragProgress: 0)));
      await tester.pump();
      final start = tester.getCenter(find.byIcon(Icons.lock_outline_rounded));

      await tester.pumpWidget(_wrap(const StreakLockHint(dragProgress: 0.9)));
      await tester.pump(const Duration(milliseconds: 200));
      final near = tester.getCenter(find.byIcon(Icons.lock_outline_rounded));

      expect(
        near.dy,
        lessThan(start.dy),
        reason: 'the padlock should move toward the travelling finger',
      );
    });
  });

  group('the camera', () {
    late String src;

    setUpAll(() {
      // Plan B, Task 2 extracted capture (permissions, camera switching,
      // segment recording, the lock gesture) out of StreakCameraScreen
      // into CaptureCameraScreen, a destination-neutral module —
      // streak_camera_contract_test.dart pins the streak BEHAVIOUR this
      // asserted on unchanged; this file follows the same source moves so
      // it keeps asserting the same guarantees against where they now
      // live.
      src =
          File(
            'lib/features/chat/presentation/screens/capture_camera_screen.dart',
          ).readAsStringSync();
    });

    test('an upward drag past the threshold locks the recording', () {
      expect(src, contains('_isLocked'));
      expect(src, contains('kStreakLockDragDistance'));
    });

    test('a locked recording survives the finger lifting', () {
      // The whole point of locking: onPressEnd must not stop a recording
      // the user deliberately locked.
      expect(
        src,
        contains('if (_isLocked) return;'),
        reason: 'releasing while locked must not end the take',
      );
    });

    test('locking is reset for the next recording', () {
      // A sticky lock would make the NEXT streak unstoppable by release.
      final resets = RegExp(r'_isLocked = false').allMatches(src).length;
      expect(resets, greaterThanOrEqualTo(2));
    });

    test('the stop button ends a locked take', () {
      // onStop routed to _onPressEnd, which returns early WHEN LOCKED --
      // the same guard that makes locking work made the stop button
      // inert, so a locked take could only end by hitting the 60s cap.
      expect(
        src,
        contains('Future<void> _stopLockedRecording()'),
        reason: 'stopping needs a path that is not gated on the lock',
      );
      expect(src, contains('onStop: () => unawaited(_stopLockedRecording())'));
    });

    test('the close button is hidden while held, not shown dead', () {
      // A visible control that does nothing is worse than no control: it
      // invites a tap and then ignores it. Held recording hides it;
      // LOCKED recording keeps it, because nothing is holding the take
      // and it must stay abandonable.
      expect(
        src,
        contains('if (!_isRecording || _isLocked)'),
        reason: 'close is hidden mid-hold and present when locked',
      );
      expect(
        src,
        isNot(
          contains('onPressed: (_isRecording && !_isLocked) || _isSending'),
        ),
        reason: 'hidden, not disabled',
      );
    });

    test('no control is rendered in a permanently dead state', () {
      // Every onPressed: null here would be a button the user can see and
      // press to no effect.
      // Narrowed to onPressed: a bare '? null' also matches ordinary
      // null-guards elsewhere in the file, which are not dead buttons.
      expect(
        RegExp(r'onPressed:[^,]*\?\s*null').hasMatch(src),
        isFalse,
        reason: 'gate visibility instead of disabling',
      );
    });

    test('resetting clears the busy flags', () {
      // _isSending is set before the transcode and cleared only on error.
      // The success path pops (or, embedded, reports out), so it never
      // mattered there -- but a cancelled review KEEPS the camera, and a
      // stuck flag left the button permanently busy: no haptic and no
      // recording on every take after the first. `reset()` (renamed from
      // `_resetCapture` and made public in the Task 2 extraction, so an
      // embedding adapter can call it after its own review is cancelled)
      // is where that clearing happens now.
      final reset = RegExp(
        r'Future<void> reset\(\) async \{[\s\S]{0,600}?\n  \}',
      ).firstMatch(src)?.group(0);

      expect(reset, isNotNull, reason: 'reset() not found');
      expect(reset, contains('_isSending = false'));
      expect(reset, contains('_isLocked = false'));
    });

    test('a press recovers from a stale sending flag', () {
      // _isSending is cleared on several paths, and missing any one of
      // them left the camera permanently unable to record -- no error, no
      // way back except leaving the screen. Nothing is staged at press
      // time, so there is no in-flight send to protect.
      expect(src, contains('streak press while sending'));
    });

    // Haptics are asserted behaviourally in
    // streak_record_button_test.dart, using FakeHaptics — a source check
    // could not tell a haptic that fires once from one that fires every
    // time, which was the reported symptom.

    test('the press haptic is not gated on the take actually starting', () {
      final button =
          File(
            'lib/features/chat/presentation/widgets/streak_record_button.dart',
          ).readAsStringSync();

      // Silence reads as a dead button. A stuck flag downstream should
      // cost the recording, never the feedback that the tap landed.
      final haptic = button.indexOf('haptics.light()');
      final start = button.indexOf('onPressStart()');
      expect(haptic, greaterThanOrEqualTo(0));
      expect(start, greaterThan(haptic), reason: 'haptic fires first');
    });

    test('iOS recording haptics span the camera screen and every take', () {
      expect(src, contains('recordingHapticsProvider'));
      expect(src, contains('_recordingHaptics.enable()'));
      expect(
        RegExp(
          r'_recordingHaptics\.enable\(\)[\s\S]{0,200}'
          r'startVideoRecording\(\)[\s\S]{0,300}'
          r'_recordingHaptics\.enable\(\)',
        ).hasMatch(src),
        isTrue,
        reason: 'the iOS flag must bracket the camera audio-session change',
      );
      expect(src, contains('_recordingHaptics.disable()'));
    });
  });
}
