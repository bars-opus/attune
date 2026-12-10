// The day patterns, second version (owner 2026-12-10): each from its own
// drawings, so the pattern says its day at a glance. Rendered by
// render_v2_test.dart.
import 'motifs.dart';
import 'seasons_v2/anniversary.dart';
import 'seasons_v2/christmas.dart';
import 'seasons_v2/milestone.dart';
import 'seasons_v2/new_year.dart';
import 'seasons_v2/valentines.dart';
import 'seasons_v2/easter.dart';
import 'seasons_v2/ramadan.dart';
import 'seasons_v2/eid.dart';

/// A day pattern's drawings and seed; [heroesInView] keeps its big pieces
/// where a phone shows them (Christmas was accepted before that rule).
typedef SeasonV2 = ({List<Motif> motifs, int seed, bool heroesInView});

final Map<String, SeasonV2> seasonsV2 = {
  'christmas': (motifs: christmasV2Motifs, seed: 23, heroesInView: false),
  'anniversary': (motifs: anniversaryV2Motifs, seed: 11, heroesInView: true),
  'milestone': (motifs: milestoneV2Motifs, seed: 13, heroesInView: true),
  'new_year': (motifs: newYearV2Motifs, seed: 17, heroesInView: true),
  'valentines': (motifs: valentinesV2Motifs, seed: 19, heroesInView: true),
  'easter': (motifs: easterV2Motifs, seed: 29, heroesInView: true),
  'ramadan': (motifs: ramadanV2Motifs, seed: 31, heroesInView: true),
  'eid': (motifs: eidV2Motifs, seed: 37, heroesInView: true),
};
