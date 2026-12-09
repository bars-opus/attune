// Where a photo comes from (owner 2026-12-07): a liquid glass menu grown
// from the tapped button, not a bottom sheet. Everywhere but chat.
import 'package:attune/core/widgets/photo_source_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  Future<ImageSource?> open(
    WidgetTester t, {
    bool video = false,
    String pick = 'Choose from library',
  }) async {
    ImageSource? got;
    var done = false;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Builder(
              builder:
                  (b) => TextButton(
                    onPressed: () async {
                      got = await showPhotoSourceSheet(b, video: video);
                      done = true;
                    },
                    child: const Text('Add'),
                  ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    expect(
      find.byType(BottomSheet),
      findsNothing,
      reason: 'a glass menu, not a sheet',
    );
    expect(find.text('Choose from library'), findsOneWidget);
    expect(
      find.text(video ? 'Record a video' : 'Take a photo'),
      findsOneWidget,
    );
    await t.tap(find.text(pick));
    await t.pumpAndSettle();
    expect(done, isTrue);
    return got;
  }

  testWidgets('photos: library or camera, from a glass menu', (t) async {
    expect(await open(t), ImageSource.gallery);
  });

  testWidgets('a video: Record a video is the camera', (t) async {
    expect(
      await open(t, video: true, pick: 'Record a video'),
      ImageSource.camera,
    );
  });

  testWidgets('the menu grows from the tapped button', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomRight,
            child: Builder(
              builder:
                  (b) => TextButton(
                    onPressed: () => showPhotoSourceSheet(b),
                    child: const Text('Add'),
                  ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    final button = t.getRect(find.text('Add'));
    final row = t.getRect(find.text('Choose from library'));
    expect(
      (row.center - button.center).distance,
      lessThan(400),
      reason: 'near the button, not a sheet at the edge',
    );
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('a screen with translations words the rows its own way', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Builder(
              builder:
                  (b) => TextButton(
                    onPressed:
                        () => showPhotoSourceSheet(
                          b,
                          libraryLabel: 'Aus der Galerie auswählen',
                          cameraLabel: 'Ein Foto machen',
                        ),
                    child: const Text('Add'),
                  ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    expect(find.text('Aus der Galerie auswählen'), findsOneWidget);
    expect(find.text('Ein Foto machen'), findsOneWidget);
    expect(find.text('Choose from library'), findsNothing);
  });
}
