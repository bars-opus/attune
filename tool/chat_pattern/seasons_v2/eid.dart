// Eid, second version. Placeholder: the first version's own drawings.
import '../motifs.dart';

final List<Motif> eidV2Motifs = [
  for (final m in eidMotifs)
    if (!attuneMotifs.contains(m)) m,
];
