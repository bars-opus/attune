import 'dart:io';

import 'support/chat_test_harness.dart';
import 'dart:typed_data';

import 'package:attune/features/chat/presentation/widgets/chat_text_field.dart';
import 'package:flutter/gestures.dart';
import 'package:attune/features/chat/presentation/widgets/chat_liquid_grow.dart';
import 'package:flutter/material.dart';
import 'package:attune/features/chat/presentation/widgets/voice_recording_scrim.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:record_platform_interface/record_platform_interface.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Fakes path_provider's platform singleton so VoiceRecorderService.start()'s
/// getTemporaryDirectory() call resolves under `flutter test` instead of
/// hitting a MissingPluginException — same pattern already used by
/// chat_state_send_voice_message_test.dart for the same underlying need.
class _FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FakePathProviderPlatform(this.tempDir);
  final Directory tempDir;

  @override
  Future<String?> getTemporaryPath() async => tempDir.path;
}

/// Fakes permission_handler's platform singleton so `Permission.microphone
/// .request()` resolves to "granted" under `flutter test` instead of
/// throwing MissingPluginException (no real platform channel is registered
/// in a widget-test host). Swapping `PermissionHandlerPlatform.instance` is
/// the package's own documented test seam — no production code changes.
class _GrantedPermissionHandlerPlatform extends PermissionHandlerPlatform
    with MockPlatformInterfaceMixin {
  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    return {for (final p in permissions) p: PermissionStatus.granted};
  }

  @override
  Future<PermissionStatus> checkPermissionStatus(Permission permission) async {
    return PermissionStatus.granted;
  }
}

/// Fakes the `record` package's platform singleton so `AudioRecorder.start()`
/// / `.stop()` succeed under `flutter test` instead of hitting a
/// MissingPluginException — same rationale as the permission fake above.
class _FakeRecordPlatform extends RecordPlatform
    with MockPlatformInterfaceMixin {
  @override
  Future<void> create(String recorderId) async {}

  @override
  Future<void> start(
    String recorderId,
    RecordConfig config, {
    required String path,
  }) async {}

  @override
  Future<Stream<Uint8List>> startStream(
    String recorderId,
    RecordConfig config,
  ) async => const Stream<Uint8List>.empty();

  @override
  Future<String?> stop(String recorderId) async => null;

  @override
  Future<void> cancel(String recorderId) async {}

  @override
  Future<void> pause(String recorderId) async {}

  @override
  Future<void> resume(String recorderId) async {}

  @override
  Future<bool> isRecording(String recorderId) async => false;

  @override
  Future<bool> isPaused(String recorderId) async => false;

  @override
  Future<bool> hasPermission(String recorderId, {bool request = true}) async =>
      true;

  @override
  Future<void> dispose(String recorderId) async {}

  @override
  Future<Amplitude> getAmplitude(String recorderId) async =>
      Amplitude(current: -30, max: -10);

  @override
  Future<bool> isEncoderSupported(
    String recorderId,
    AudioEncoder encoder,
  ) async => true;

  @override
  Future<List<InputDevice>> listInputDevices(String recorderId) async => [];

  @override
  Stream<RecordState> onStateChanged(String recorderId) => const Stream.empty();
}

Future<void> _pump(
  WidgetTester tester, {
  required TextEditingController controller,
  FocusNode? focusNode,
  bool dismissOnBackgroundTap = false,
  VoidCallback? onSend,
  VoidCallback? onOpenTranslator,
  VoidCallback? onAttachImage,
  VoidCallback? onAttachVideo,
  VoidCallback? onAttachFile,
  VoidCallback? onAttachCamera,
  VoidCallback? onSharePlan,
  VoidCallback? onShareContact,
  VoidCallback? onSendLongPress,
  VoidCallback? onCaptureVideo,
  VoidCallback? onOpenGames,
  bool showTranslator = false,
  bool showAttachImage = false,
  bool showAttachVideo = false,
  bool showVoiceMessage = false,
  bool showCaptureVideo = false,
  bool showGames = false,
  bool enabled = true,
}) {
  final composer = ChatTextField(
    controller: controller,
    focusNode: focusNode,
    onSend: onSend ?? () {},
    onOpenTranslator: onOpenTranslator,
    onAttachImage: onAttachImage,
    onAttachVideo: onAttachVideo,
    onAttachFile: onAttachFile,
    onAttachCamera: onAttachCamera,
    onSharePlan: onSharePlan,
    onShareContact: onShareContact,
    onSendLongPress: onSendLongPress,
    onCaptureVideo: onCaptureVideo,
    onOpenGames: onOpenGames,
    showTranslator: showTranslator,
    showAttachImage: showAttachImage,
    showAttachVideo: showAttachVideo,
    showVoiceMessage: showVoiceMessage,
    showCaptureVideo: showCaptureVideo,
    showGames: showGames,
    enabled: enabled,
  );
  return tester.pumpWidget(
    withScreenUtil(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body:
              dismissOnBackgroundTap
                  ? Builder(
                    builder:
                        (context) => GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: () => FocusScope.of(context).unfocus(),
                          child: composer,
                        ),
                  )
                  : composer,
        ),
      ),
    ),
  );
}

void main() {
  // The press-and-hold recording gesture drives VoiceRecorderService, which
  // talks to the path_provider, permission_handler, and record plugins over
  // platform channels — unavailable under `flutter test`. Swap in fakes for
  // the duration of this file's tests only (restored after) so
  // getTemporaryDirectory(), Permission.microphone.request(), and
  // AudioRecorder.start()/stop() resolve instead of throwing
  // MissingPluginException.
  final realPathProviderPlatform = PathProviderPlatform.instance;
  final realPermissionPlatform = PermissionHandlerPlatform.instance;
  final realRecordPlatform = RecordPlatform.instance;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('chat_text_field_test');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir);
    PermissionHandlerPlatform.instance = _GrantedPermissionHandlerPlatform();
    RecordPlatform.instance = _FakeRecordPlatform();
  });

  tearDown(() async {
    PathProviderPlatform.instance = realPathProviderPlatform;
    PermissionHandlerPlatform.instance = realPermissionPlatform;
    RecordPlatform.instance = realRecordPlatform;
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets('send is disabled when empty and enabled once text is entered', (
    tester,
  ) async {
    final controller = TextEditingController();
    var sent = 0;
    await _pump(
      tester,
      controller: controller,
      onSend: () => sent++,
      showVoiceMessage: false,
    );

    // The send icon is present but its GestureDetector.onTap is null while
    // empty (the composer's own _ComposerIcon, not a Material IconButton —
    // tapping does nothing).
    await tester.tap(find.byIcon(Icons.send_rounded));
    expect(sent, 0);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();

    await tester.tap(find.byIcon(Icons.send_rounded));
    expect(sent, 1);
  });

  testWidgets('sending keeps an already-focused composer focused', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await _pump(
      tester,
      controller: controller,
      focusNode: focusNode,
      dismissOnBackgroundTap: true,
      onSend: () {
        controller.clear();
        focusNode.unfocus();
      },
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('translator entry only appears with non-empty text (Spec 10)', (
    tester,
  ) async {
    final controller = TextEditingController();
    await _pump(
      tester,
      controller: controller,
      showTranslator: true,
      onOpenTranslator: () {},
    );

    expect(find.byIcon(Icons.help_outline_rounded), findsNothing);

    await tester.enterText(find.byType(TextField), 'draft');
    await tester.pump();
    expect(find.byIcon(Icons.help_outline_rounded), findsOneWidget);
  });

  testWidgets('translator entry stays hidden when flag is off', (tester) async {
    final controller = TextEditingController(text: 'draft');
    await _pump(tester, controller: controller, showTranslator: false);
    expect(find.byIcon(Icons.help_outline_rounded), findsNothing);
  });

  testWidgets('attach-image button visibility follows its flag', (
    tester,
  ) async {
    final controller = TextEditingController();
    await _pump(tester, controller: controller, showAttachImage: false);
    // The in-pill paperclip only renders when media/files are available
    // for the attachment sheet.
    expect(find.byIcon(Icons.attach_file_rounded), findsNothing);

    await _pump(
      tester,
      controller: controller,
      showAttachImage: true,
      onAttachImage: () {},
    );
    expect(find.byIcon(Icons.attach_file_rounded), findsOneWidget);
  });

  testWidgets('disabled composer prevents send even with text', (tester) async {
    final controller = TextEditingController(text: 'hi');
    var sent = 0;
    await _pump(
      tester,
      controller: controller,
      enabled: false,
      onSend: () => sent++,
    );

    await tester.tap(find.byIcon(Icons.send_rounded));
    expect(sent, 0);
  });

  testWidgets(
    'shows mic icon (not send) when text is empty and voice messages are on',
    (tester) async {
      final controller = TextEditingController();
      await _pump(tester, controller: controller, showVoiceMessage: true);
      expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
      expect(find.byIcon(Icons.send_rounded), findsNothing);
    },
  );

  testWidgets(
    'shows send icon (not mic) once text is entered, even with voice messages on',
    (tester) async {
      final controller = TextEditingController();
      await _pump(tester, controller: controller, showVoiceMessage: true);
      await tester.enterText(find.byType(TextField), 'hello');
      await tester.pump();
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
      expect(find.byIcon(Icons.mic_none_rounded), findsNothing);
    },
  );

  testWidgets(
    'mic stays absent when showVoiceMessage is false, regardless of text',
    (tester) async {
      final controller = TextEditingController();
      await _pump(tester, controller: controller, showVoiceMessage: false);
      expect(find.byIcon(Icons.mic_none_rounded), findsNothing);
      // send is present-but-disabled while empty when no voice shortcut is
      // available, per the existing test above.
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    },
  );

  testWidgets('idle composer shows attachment, games, and microphone', (
    tester,
  ) async {
    await _pump(
      tester,
      controller: TextEditingController(),
      showCaptureVideo: true,
      onCaptureVideo: () {},
      showVoiceMessage: true,
      showGames: true,
      onOpenGames: () {},
      showAttachImage: true,
      onAttachImage: () {},
      showAttachVideo: true,
      onAttachVideo: () {},
      onAttachFile: () {},
    );

    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
    expect(find.byIcon(Icons.sports_esports_outlined), findsOneWidget);
    expect(find.byIcon(Icons.attach_file_rounded), findsOneWidget);
    expect(find.byIcon(Icons.image_outlined), findsNothing);
    expect(find.byIcon(Icons.videocam_outlined), findsNothing);
    expect(find.byIcon(Icons.insert_drive_file_outlined), findsNothing);
  });

  testWidgets(
    'pressing and holding the mic starts recording and raises the scrim',
    (tester) async {
      final controller = TextEditingController();
      await _pump(tester, controller: controller, showVoiceMessage: true);

      // tester.longPress() presses AND releases in one call (a down/up pair
      // separated by kLongPressTimeout), which would also fire
      // onLongPressEnd before this test gets to assert. Press and hold
      // manually via TestGesture instead, so the recording is still in
      // progress when we check.
      final gesture = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.mic_none_rounded)),
      );
      await tester.pump(kLongPressTimeout + kPressTimeout);
      // Let the async permission-request/start chain resolve and rebuild.
      await tester.pump();

      // The recording UI now lives on a dimmed overlay above the composer
      // (the same treatment as the focused message-action menu), rather
      // than a bar that replaced the text field in place.
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(VoiceRecordingScrim), findsOneWidget);

      // Release so the test's pending timers (elapsed ticker) are cleaned up
      // rather than leaking into pumpWidget's teardown/leak checks.
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    },
  );

  // The couple's moments moved to Chat details (owner 2026-12-09): the
  // attachment sheet keeps only things to send.
  testWidgets('the attachment sheet holds only things to send', (tester) async {
    await _pump(
      tester,
      controller: TextEditingController(),
      showAttachImage: true,
      onAttachImage: () {},
    );
    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Photos & videos'), findsOneWidget);
    for (final moment in [
      'I noticed…',
      'Share a win',
      'Ask for support',
      'In a hard moment',
    ]) {
      expect(find.text(moment), findsNothing, reason: moment);
    }
  });

  // Owner 2026-12-12: the attach menu threw ("Invalid argument") when it
  // was taller than the room above the composer — a short screen, large
  // text, or every option on. It now opens without error.
  testWidgets('the attach menu opens on a short screen with every option', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(844 * 3, 390 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      controller: TextEditingController(),
      showAttachImage: true,
      showAttachVideo: true,
      onAttachImage: () {},
      onAttachVideo: () {},
      onAttachFile: () {},
      onAttachCamera: () {},
      onSharePlan: () {},
      onShareContact: () {},
    );
    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Photos & videos'), findsOneWidget);
    // Every row stays on the screen: the list scrolls rather than running
    // off the top, the nearest rows showing first.
    final rows = find.byType(LiquidGrow);
    final list = find.ancestor(
      of: rows.first,
      matching: find.byType(SingleChildScrollView),
    );
    expect(list, findsOneWidget);
    // The list itself sits below the status bar; rows above it scroll in.
    expect(tester.getRect(list).top, greaterThanOrEqualTo(0));
    await tester.drag(list, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(tester.getRect(rows.first).top, greaterThanOrEqualTo(0));
  });

  testWidgets('attach rows cascade up from the paperclip, as Quick actions', (
    tester,
  ) async {
    await _pump(
      tester,
      controller: TextEditingController(),
      showAttachImage: true,
      onAttachImage: () {},
    );
    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await tester.pump();
    final rows = find.byType(LiquidGrow);
    expect(rows, findsAtLeastNWidgets(2));
    final count = tester.widgetList(rows).length;
    final nearest = tester.renderObject<RenderBox>(rows.last);

    // First frame: the close button (last, by the paperclip) is the
    // paperclip button's small circle of glass.
    RRect? glass;
    expect(
      nearest,
      paints..something((method, args) {
        if (method != #drawRRect) return false;
        glass = args[0] as RRect;
        return true;
      }),
    );
    expect(glass!.width, closeTo(glass!.height, 1));
    expect(glass!.width, lessThan(80));

    // A beat later the cascade runs upward: each row behind the one below.
    await tester.pump(const Duration(milliseconds: 120));
    double grown(int i) => tester.widget<LiquidGrow>(rows.at(i)).value;
    // Every row, Location included, cascades; the close button runs on
    // the menu's own clock, as the heart's pill.
    for (var i = 0; i < count - 2; i++) {
      expect(grown(i), lessThanOrEqualTo(grown(i + 1)), reason: 'row $i');
    }
    expect(grown(count - 2), greaterThan(0));
    expect(
      find.ancestor(
        of: find.byIcon(Icons.close_rounded),
        matching: rows.last,
      ),
      findsOneWidget,
    );

    await tester.pumpAndSettle();
    for (var i = 0; i < count; i++) {
      expect(
        tester.renderObject<RenderBox>(rows.at(i)),
        isNot(paints..something((method, _) => method == #drawRRect)),
        reason: 'row $i',
      );
    }
  });

  testWidgets('Spec 8: long-press send opens repair, never sends', (tester) async {
    final taps = <String>[];
    final controller = TextEditingController(text: 'draft');
    await _pump(
      tester,
      controller: controller,
      showAttachImage: true,
      onAttachImage: () {},
      onSend: () => taps.add('send'),
      onSendLongPress: () => taps.add('repair'),
    );
    await tester.pump();
    await tester.longPress(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(taps, ['repair']);
    expect(controller.text, 'draft');
  });

  testWidgets('Camera sits right under Photos & videos (owner 2026-12-11)', (
    tester,
  ) async {
    var cameraCalled = 0;
    await _pump(
      tester,
      controller: TextEditingController(),
      showAttachImage: true,
      onAttachImage: () {},
      onAttachCamera: () => cameraCalled++,
      onAttachFile: () {},
    );

    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await tester.pumpAndSettle();

    final photos = tester.getTopLeft(find.text('Photos & videos'));
    final camera = tester.getTopLeft(find.text('Camera'));
    final files = tester.getTopLeft(find.text('Documents'));
    // The rows cascade up from the paperclip: the first entry is on top.
    expect(photos.dy, lessThan(camera.dy));
    expect(camera.dy, lessThan(files.dy));

    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();
    expect(cameraCalled, 1);
  });

  testWidgets('Plans opens the plan picker (owner 2026-12-11)', (
    tester,
  ) async {
    var plans = 0;
    await _pump(
      tester,
      controller: TextEditingController(),
      showAttachImage: true,
      onAttachImage: () {},
      onSharePlan: () => plans++,
    );
    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plans'));
    await tester.pumpAndSettle();
    expect(plans, 1);
  });

  testWidgets('Contact sits right after Plans and opens the contact flow', (
    tester,
  ) async {
    var contacts = 0;
    await _pump(
      tester,
      controller: TextEditingController(),
      showAttachImage: true,
      onAttachImage: () {},
      onSharePlan: () {},
      onShareContact: () => contacts++,
    );
    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await tester.pumpAndSettle();
    final plans = tester.getTopLeft(find.text('Plans'));
    final contact = tester.getTopLeft(find.text('Contact'));
    final location = tester.getTopLeft(find.text('Location'));
    // The menu runs in one direction; Contact is between Plans and
    // Location whichever way that is.
    expect(
      (contact.dy - plans.dy).sign,
      (location.dy - contact.dy).sign,
      reason: 'Contact comes right after Plans',
    );
    await tester.tap(find.text('Contact'));
    await tester.pumpAndSettle();
    expect(contacts, 1);
  });

  testWidgets('no contact callback (flag off), no Contact entry', (
    tester,
  ) async {
    await _pump(
      tester,
      controller: TextEditingController(),
      showAttachImage: true,
      onAttachImage: () {},
      onSharePlan: () {},
    );
    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Plans'), findsOneWidget);
    expect(find.text('Contact'), findsNothing);
  });

  testWidgets('no camera callback, no Camera entry', (tester) async {
    await _pump(
      tester,
      controller: TextEditingController(),
      showAttachImage: true,
      onAttachImage: () {},
    );
    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Camera'), findsNothing);
  });

  testWidgets(
    'one Photos & videos entry opens the gallery (owner 2026-12-11)',
    (tester) async {
      var attachImageCalled = 0;
      await _pump(
        tester,
        controller: TextEditingController(),
        showAttachImage: true,
        onAttachImage: () => attachImageCalled++,
        showAttachVideo: true,
        onAttachVideo: () {},
        onAttachFile: () {},
      );

      await tester.tap(find.byIcon(Icons.attach_file_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Photos & videos'), findsOneWidget);
      expect(find.text('Photos'), findsNothing);
      expect(find.text('Video'), findsNothing);
      expect(find.text('Documents'), findsOneWidget);
      expect(find.text('Games'), findsNothing);

      await tester.tap(find.text('Photos & videos'));
      await tester.pumpAndSettle();

      expect(attachImageCalled, 1);
      expect(find.text('Photos & videos'), findsNothing);
    },
  );

  testWidgets(
    'with photos off, Photos & videos opens the video pick',
    (tester) async {
      var attachVideoCalled = 0;
      await _pump(
        tester,
        controller: TextEditingController(),
        showAttachVideo: true,
        onAttachVideo: () => attachVideoCalled++,
        onAttachFile: () {},
      );

      await tester.tap(find.byIcon(Icons.attach_file_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Photos & videos'));
      await tester.pumpAndSettle();

      expect(attachVideoCalled, 1);
    },
  );

  testWidgets(
    'streak camera icon absent by default, existing attach/voice icons unaffected',
    (tester) async {
      final controller = TextEditingController();
      await _pump(
        tester,
        controller: controller,
        showAttachImage: true,
        onAttachImage: () {},
        showAttachVideo: true,
        onAttachVideo: () {},
        showVoiceMessage: true,
        // showCaptureVideo/onCaptureVideo deliberately omitted — this is
        // the additive-only guarantee: the new pair must default to
        // absent/off without disturbing any of the three pre-existing
        // pairs.
      );

      expect(find.byIcon(Icons.photo_camera_outlined), findsNothing);
      expect(find.byIcon(Icons.attach_file_rounded), findsOneWidget);
      expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'camera action appears as leading composer button and calls onCaptureVideo',
    (tester) async {
      var captureVideoCalled = 0;
      final controller = TextEditingController();
      await _pump(
        tester,
        controller: controller,
        showCaptureVideo: true,
        onCaptureVideo: () => captureVideoCalled++,
      );

      expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.photo_camera_outlined));
      await tester.pumpAndSettle();
      expect(captureVideoCalled, 1);
    },
  );

  testWidgets('camera action hides while typing to give the field more room', (
    tester,
  ) async {
    final controller = TextEditingController();
    await _pump(
      tester,
      controller: controller,
      showCaptureVideo: true,
      onCaptureVideo: () {},
      showVoiceMessage: true,
    );

    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.photo_camera_outlined), findsNothing);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
  });
}
