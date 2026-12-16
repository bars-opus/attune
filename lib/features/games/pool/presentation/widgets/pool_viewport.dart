import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter/widgets.dart';

/// Where the table sits on the screen, and the way between table metres and
/// screen pixels (Spec §2, §8.1).
///
/// The table is drawn the same way up for both partners: the head (where
/// the break is taken, `y < 0`) at the bottom of the screen, `x` to the
/// right. The cloth is 2:1, the rails are the same width all round, and the
/// whole table (rails included) is as large as [size] allows, centred.
@immutable
class PoolViewport {
  PoolViewport(this.size, this.table) {
    final w = table.halfWidth / poolUnitsPerMetre + railMetres;
    final h = table.halfLength / poolUnitsPerMetre + railMetres;
    final sx = size.width / (2 * w);
    final sy = size.height / (2 * h);
    scale = sx < sy ? sx : sy;
    centre = Offset(size.width / 2, size.height / 2);
  }

  /// The space the table is drawn in.
  final Size size;
  final PoolTable table;

  /// Cushion and wood, from the cushion's nose to the table's outer edge.
  /// Wide enough to hold the middle pockets' holes (their capture circle
  /// reaches 0.113 m past the nose) with their brass lip.
  static const double railMetres = 0.118;

  /// Of [railMetres], the cushion (cloth-covered rubber) nearest the nose.
  static const double cushionMetres = 0.032;

  /// The smallest a pocket's tap target may be (Spec §10).
  static const double minTarget = 48;

  /// Pixels per metre.
  late final double scale;
  late final Offset centre;

  /// The playing surface, cushion nose to cushion nose.
  Rect get cloth => Rect.fromCenter(
    center: centre,
    width: 2 * table.halfWidth / poolUnitsPerMetre * scale,
    height: 2 * table.halfLength / poolUnitsPerMetre * scale,
  );

  /// The whole table, rails included.
  Rect get outer => cloth.inflate(railMetres * scale);

  double get ballRadius => poolBallRadius * scale;

  /// A table point, in metres, on the screen.
  Offset toScreen(double xM, double yM) =>
      Offset(centre.dx + xM * scale, centre.dy - yM * scale);

  /// A screen point, in table metres.
  (double, double) toTable(Offset at) => (
    (at.dx - centre.dx) / scale,
    (centre.dy - at.dy) / scale,
  );

  /// A table point in u, on the screen.
  Offset toScreenU(int x, int y) =>
      toScreen(x / poolUnitsPerMetre, y / poolUnitsPerMetre);

  /// The centre of [pocket]'s hole on the screen.
  Offset pocketCentre(int pocket) {
    final c = table.pockets[pocket].capture;
    return toScreenU(c.$1, c.$2);
  }

  /// The hole's radius on the screen.
  double pocketRadius(int pocket) =>
      table.pockets[pocket].captureRadius / poolUnitsPerMetre * scale;

  /// Where a tap calls [pocket]: at least 48×48, over the pocket, moved
  /// inside [size] where the pocket is near its edge.
  Rect pocketTarget(int pocket) {
    final c = pocketCentre(pocket);
    final side = 2 * pocketRadius(pocket);
    final s = side > minTarget ? side : minTarget;
    // Left and top first, then the size, so the size stays exact.
    var left = c.dx - s / 2, top = c.dy - s / 2;
    if (left + s > size.width) left = size.width - s;
    if (top + s > size.height) top = size.height - s;
    if (left < 0) left = 0;
    if (top < 0) top = 0;
    return Rect.fromLTWH(left, top, s, s);
  }

  @override
  bool operator ==(Object other) =>
      other is PoolViewport && other.size == size && other.table == table;

  @override
  int get hashCode => Object.hash(size, table);
}
