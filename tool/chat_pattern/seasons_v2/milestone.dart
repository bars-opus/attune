// Milestone, second version. Placeholder: the first version's own drawings.
import '../motifs.dart';

final List<Motif> milestoneV2Motifs = [
  for (final m in milestoneMotifs)
    if (!attuneMotifs.contains(m)) m,
];
