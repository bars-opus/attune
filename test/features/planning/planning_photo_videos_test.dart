// Memories videos (docs/superpowers/plans/2026-12-07-memories-video-calendar-map.md,
// Round 1): a photo block takes videos as well as photos. The phone trims
// and compresses (chat's pipeline); the app uploads the poster, then the
// video, then lists it. The stack shows the poster with a play badge; the
// viewer plays it.
import 'dart:io';
import 'dart:typed_data';

import 'package:attune/core/widgets/media/stacked_media_cards.dart';
import 'package:attune/features/chat/presentation/widgets/video_message_player.dart';
import 'package:attune/features/planning/data/planning_media.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/photo_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
const _dir = 'r1/e1';

Map<String, dynamic> _block(
  List<String> paths, {
  Map<String, dynamic> videos = const {},
  int version = 1,
}) => fakeBlockJson(
  id: 'ph',
  type: 'photo',
  payload: {'title': 'Memories', 'paths': paths, 'videos': videos},
  version: version,
);

const _meta = {'duration_ms': 12500, 'width': 720, 'height': 1280};

void main() {
  test('a video path, its poster and its details', () {
    expect(planningIsVideoPath('$_dir/a.mp4'), isTrue);
    expect(planningIsVideoPath('$_dir/a.jpg'), isFalse);
    expect(planningPosterPath('$_dir/a.mp4'), '$_dir/a.jpg');
    expect(planningPosterPath('$_dir/a.jpg'), '$_dir/a.jpg');
    final b = PlanningBlock.fromJson(
      _block(['$_dir/a.jpg', '$_dir/v.mp4'], videos: {'$_dir/v.mp4': _meta}),
    );
    expect(b.videoMeta('$_dir/v.mp4')?.durationMs, 12500);
    expect(b.videoMeta('$_dir/v.mp4')?.height, 1280);
    expect(b.videoMeta('$_dir/a.jpg'), isNull);
  });

  testWidgets('Add a video: poster, then video, then listed with its details', (
    t,
  ) async {
    final media = FakePlanningMediaGateway();
    final file = File(
      '${Directory.systemTemp.createTempSync('pv').path}/clip.mp4',
    )..writeAsBytesSync([0, 1]);
    final g = FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [_block([])]),
      'add_planning_video':
          (p) => _block(
            [p['p_path'] as String],
            videos: {p['p_path'] as String: _meta},
            version: 2,
          ),
    });
    await t.pumpWidget(
      planningTestApp(
        g,
        _screen,
        media: media,
        overrides: [
          planningVideoPickerProvider.overrideWithValue(
            (_, __) async => PlanningPreparedVideo(
              file: file,
              poster: Uint8List.fromList([1, 2, 3]),
              durationMs: 12500,
              width: 720,
              height: 1280,
            ),
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Add a video'));
    await t.pumpAndSettle();

    final call = g.callsTo('add_planning_video').single;
    final path = call['p_path'] as String;
    expect(path, startsWith('$_dir/'));
    expect(path, endsWith('.mp4'));
    expect(call['p_duration_ms'], 12500);
    expect(call['p_width'], 720);
    expect(call['p_height'], 1280);
    expect(media.uploads.single.$1, planningPosterPath(path));
    expect(media.videoUploads.single, (path, file));
    expect(
      file.existsSync(),
      isFalse,
      reason: 'the compressed copy is not left in temp',
    );
    expect(
      t.widget<StackedMediaCards>(find.byType(StackedMediaCards)).itemCount,
      1,
    );
  });

  testWidgets('no video picked: nothing uploaded', (t) async {
    final media = FakePlanningMediaGateway();
    final g = FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [_block([])]),
    });
    await t.pumpWidget(
      planningTestApp(
        g,
        _screen,
        media: media,
        overrides: [
          planningVideoPickerProvider.overrideWithValue((_, __) async => null),
        ],
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Add a video'));
    await t.pumpAndSettle();
    expect(media.uploads, isEmpty);
    expect(media.videoUploads, isEmpty);
    expect(g.callsTo('add_planning_video'), isEmpty);
  });

  testWidgets('a video in the stack shows its poster and a play badge', (
    t,
  ) async {
    final g = FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            blocks: [
              _block(
                ['$_dir/v.mp4', '$_dir/a.jpg'],
                videos: {'$_dir/v.mp4': _meta},
              ),
            ],
          ),
    });
    await t.pumpWidget(planningTestApp(g, _screen));
    await t.pumpAndSettle();
    final shown = t
        .widgetList<PlanningStoredImage>(find.byType(PlanningStoredImage))
        .map((w) => w.path);
    expect(shown, contains('$_dir/v.jpg'));
    expect(shown, isNot(contains('$_dir/v.mp4')));
    expect(
      find.byKey(const ValueKey('planning-video-badge-$_dir/v.mp4')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('planning-video-badge-$_dir/a.jpg')),
      findsNothing,
    );
  });

  testWidgets('the viewer plays a video and removes it as a video', (t) async {
    final g = FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            blocks: [
              _block(['$_dir/v.mp4'], videos: {'$_dir/v.mp4': _meta}),
            ],
          ),
    });
    await t.pumpWidget(planningTestApp(g, _screen));
    await t.pumpAndSettle();
    await t.tap(find.byType(StackedMediaCards));
    await t.pumpAndSettle();
    final player = t.widget<VideoMessagePlayer>(
      find.byType(VideoMessagePlayer),
    );
    expect(player.videoUrl, 'https://storage.test/$_dir/v.mp4');
    expect(player.thumbnailUrl, 'https://storage.test/$_dir/v.jpg');
    expect(player.durationMs, 12500);
    await t.tap(find.byTooltip('Remove video'));
    await t.pumpAndSettle();
    expect(find.text('Remove this video?'), findsOneWidget);
  });

  testWidgets('the add buttons offer photos, a video and a link', (t) async {
    final g = FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [_block([])]),
    });
    await t.pumpWidget(planningTestApp(g, _screen));
    await t.pumpAndSettle();
    expect(find.text('Add photos'), findsOneWidget);
    expect(find.text('Add a video'), findsOneWidget);
    expect(find.text('Add from a link'), findsOneWidget);
  });

  // Review fix: a trip's hero is its Cover, and never shows a video file.
  FakePlanningGateway trip(List<Map<String, dynamic>> blocks) =>
      FakePlanningGateway({
        'get_planning_entry':
            (_) => fakeEntryDetailJson(
              title: 'Dubai',
              seedKey: 'trips',
              categoryName: 'Trips',
              blocks: blocks,
            ),
      });

  testWidgets('a trip opens on its Cover, even under another photo block', (
    t,
  ) async {
    await t.pumpWidget(
      planningTestApp(
        trip([
          fakeBlockJson(
            id: 'mem',
            type: 'photo',
            sortKey: 'a',
            payload: {
              'title': 'Photos',
              'paths': ['$_dir/v.mp4'],
              'videos': {'$_dir/v.mp4': _meta},
            },
          ),
          fakeBlockJson(
            id: 'ph',
            type: 'photo',
            sortKey: 'b',
            payload: {
              'title': 'Cover',
              'paths': ['$_dir/c.jpg'],
            },
          ),
        ]),
        _screen,
      ),
    );
    await t.pumpAndSettle();
    final shown = t
        .widgetList<PlanningStoredImage>(
          find.byType(PlanningStoredImage, skipOffstage: false),
        )
        .map((w) => w.path);
    expect(shown, contains('$_dir/c.jpg'));
    expect(shown, isNot(contains('$_dir/v.mp4')));
  });

  testWidgets('a trip whose only photos are a video shows its poster', (
    t,
  ) async {
    await t.pumpWidget(
      planningTestApp(
        trip([
          fakeBlockJson(
            id: 'mem',
            type: 'photo',
            payload: {
              'title': 'Photos',
              'paths': ['$_dir/v.mp4'],
              'videos': {'$_dir/v.mp4': _meta},
            },
          ),
        ]),
        _screen,
      ),
    );
    await t.pumpAndSettle();
    final shown = t
        .widgetList<PlanningStoredImage>(
          find.byType(PlanningStoredImage, skipOffstage: false),
        )
        .map((w) => w.path);
    expect(shown, isNot(contains('$_dir/v.mp4')));
  });
}
