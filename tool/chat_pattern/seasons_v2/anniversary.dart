// Anniversary, second version. Placeholder: the first version's own drawings.
import '../motifs.dart';

final List<Motif> anniversaryV2Motifs = [
  for (final m in anniversaryMotifs)
    if (!attuneMotifs.contains(m)) m,
];
