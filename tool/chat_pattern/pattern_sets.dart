// The chat's pattern sets (seasonal chat patterns, owner 2026-12-09): the
// standard tile and one per day pattern, each its own motifs and seed.
// `standard` must stay exactly today's tile (attuneMotifs, seed 7).
import 'motifs.dart';

typedef PatternSet = ({List<Motif> motifs, int seed});

final Map<String, PatternSet> chatPatternSets = {
  'standard': (motifs: attuneMotifs, seed: 7),
  'anniversary': (motifs: anniversaryMotifs, seed: 11),
  'milestone': (motifs: milestoneMotifs, seed: 13),
  'new_year': (motifs: newYearMotifs, seed: 17),
  'valentines': (motifs: valentinesMotifs, seed: 19),
  'christmas': (motifs: christmasMotifs, seed: 23),
  'easter': (motifs: easterMotifs, seed: 29),
  'ramadan': (motifs: ramadanMotifs, seed: 31),
  'eid': (motifs: eidMotifs, seed: 37),
};

/// Where each set's tile goes: the standard one keeps its old path.
String chatPatternAssetPath(String key) =>
    key == 'standard'
        ? 'assets/images/attune_chat_pattern.png'
        : 'assets/images/chat_patterns/$key.png';
