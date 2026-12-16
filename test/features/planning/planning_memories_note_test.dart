// Memories (owner 2026-12-07): a date night's photos are the night's
// memories. While none are added, an info note under "Add photos" / "Add
// from a link" says what goes there. Other photo blocks (a Trips Cover) show
// no note.
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
const _note =
    'Keep the moments from this date here: the photos and videos you took '
    'together. Already shared them online? Just add the link. You can find '
    'this date again on your calendar and map.';
const _ideaLinkNote =
    'Saw a date like this online? Add the link to the post, video or photo '
    'that gave you the idea, so you can both look back at it while you plan.';

FakePlanningGateway _gateway(String title, List<String> paths) =>
    FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            blocks: [
              fakeBlockJson(
                id: 'ph',
                type: 'photo',
                payload: {'title': title, 'paths': paths},
              ),
            ],
          ),
    });

void main() {
  testWidgets('empty Memories: the info note sits under the add buttons', (
    t,
  ) async {
    await t.pumpWidget(planningTestApp(_gateway('Memories', []), _screen));
    await t.pumpAndSettle();
    expect(find.text('Memories'), findsOneWidget);
    final note = find.byKey(const ValueKey('planning-memories-note'));
    expect(note, findsOneWidget);
    expect(
      find.descendant(of: note, matching: find.byType(SemanticContainerWidget)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: note, matching: find.text(_note)),
      findsOneWidget,
    );
    expect(
      t.getTopLeft(note).dy,
      greaterThan(t.getBottomLeft(find.text('Add photos')).dy),
      reason: 'under Add photos / Add from a link',
    );
  });

  testWidgets('Memories with a photo: no note', (t) async {
    await t.pumpWidget(
      planningTestApp(_gateway('Memories', ['r1/e1/a.jpg']), _screen),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('planning-memories-note')), findsNothing);
  });

  testWidgets('a Trips Cover shows no memories note', (t) async {
    await t.pumpWidget(planningTestApp(_gateway('Cover', []), _screen));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('planning-memories-note')), findsNothing);
  });

  // A date's Idea link (owner 2026-12-07): while empty, what it is for.
  FakePlanningGateway linkGateway(String label, {String? url}) => FakePlanningGateway({
        'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [
              fakeBlockJson(id: 'ln', type: 'link', payload: {'label': label, if (url != null) 'url': url}),
            ]),
      });

  testWidgets('empty Idea link: a note says what link goes there', (t) async {
    await t.pumpWidget(planningTestApp(linkGateway('Idea link'), _screen));
    await t.pumpAndSettle();
    final note = find.byKey(const ValueKey('planning-idea-link-note'));
    expect(note, findsOneWidget);
    expect(find.descendant(of: note, matching: find.byType(SemanticContainerWidget)), findsOneWidget);
    expect(find.descendant(of: note, matching: find.text(_ideaLinkNote)), findsOneWidget);
    expect(t.getTopLeft(note).dy, greaterThan(t.getBottomLeft(find.text('Add link')).dy), reason: 'under Add link');
    final box = find.descendant(of: note, matching: find.byType(SemanticContainerWidget));
    expect(t.getSize(box).width, greaterThan(t.getSize(find.text('Add link')).width * 3), reason: 'the card\'s full width');
  });

  testWidgets('an Idea link with its address: no note', (t) async {
    await t.pumpWidget(planningTestApp(linkGateway('Idea link', url: 'https://example.com/date'), _screen));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('planning-idea-link-note')), findsNothing);
  });

  testWidgets('another empty link: no note', (t) async {
    await t.pumpWidget(planningTestApp(linkGateway('Tickets'), _screen));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('planning-idea-link-note')), findsNothing);
  });
}
