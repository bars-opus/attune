// supabase/functions/pool-shot/table.ts
// The 7-foot table in u (0.05 mm), origin at the centre, x across (right
// positive), y along (foot positive): Spec §3.1 and §3.6, written by hand.
// sanity.test.ts holds it equal to the `table` the Dart engine writes into
// fixtures/shots.json (PoolTable.sevenFoot). Pocket ids are the wire's:
// 0 bottom left, 1 bottom right, 2 middle left, 3 middle right, 4 top left,
// 5 top right.
export const TABLE: {
  halfWidth: number;
  halfLength: number;
  headString: number;
  ballRadius: number;
  ballDiameter: number;
  pockets: { id: number; capture: [number, number]; captureRadius: number }[];
} = {
  halfWidth: 9906,
  halfLength: 19812,
  headString: -9906,
  ballRadius: 571.5,
  ballDiameter: 1143,
  pockets: [
    { id: 0, capture: [-10066, -19972], captureRadius: 1300 },
    { id: 1, capture: [10066, -19972], captureRadius: 1300 },
    { id: 2, capture: [-10906, 0], captureRadius: 1260 },
    { id: 3, capture: [10906, 0], captureRadius: 1260 },
    { id: 4, capture: [-10066, 19972], captureRadius: 1300 },
    { id: 5, capture: [10066, 19972], captureRadius: 1300 },
  ],
};
