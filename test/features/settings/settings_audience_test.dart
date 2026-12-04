// Owner 2026-12-02: Settings shows a personal row only when it means
// something to this person; everything while nothing is known yet.
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/features/settings/data/settings_audience.dart';
import 'package:flutter_test/flutter_test.dart';

SettingsAudience _of({
  bool known = true,
  LinkState link = LinkState.none,
  AppPath? path,
  bool dating = false,
  int? muted = 0,
}) => SettingsAudience.of(
  known: known,
  link: link,
  path: path,
  datingEnrolled: dating,
  muted: muted,
);

void main() {
  test('nothing known yet: every personal row shows', () {
    final a = _of(known: false);
    expect([
      a.chat,
      a.relationship,
      a.outsidePerspective,
    ], everyElement(isTrue));
  });

  test('a linked couple: chat feel, relationship, counselling', () {
    final a = _of(link: LinkState.linked, path: AppPath.relationship);
    expect([
      a.chat,
      a.relationship,
      a.outsidePerspective,
    ], everyElement(isTrue));
  });

  test('paused: still pause and end; ended: chat feel, not relationship', () {
    expect(_of(link: LinkState.paused).relationship, isTrue);
    final ended = _of(link: LinkState.endedWindow);
    expect(ended.chat, isTrue);
    expect(ended.relationship, isFalse);
  });

  test('just for me, no partner: no chat feel, no relationship', () {
    final a = _of(path: AppPath.justMe);
    expect(a.chat, isFalse);
    expect(a.relationship, isFalse);
    expect(a.outsidePerspective, isTrue);
  });

  test('dating, no partner: chat feel, no counselling', () {
    final a = _of(path: AppPath.dating, dating: true);
    expect(a.chat, isTrue);
    expect(a.relationship, isFalse);
    expect(a.outsidePerspective, isFalse);
  });

  test('muted only with someone on the list', () {
    expect(_of().muted, isFalse);
    expect(_of(muted: null).muted, isFalse);
    expect(_of(muted: 2).muted, isTrue);
  });
}
