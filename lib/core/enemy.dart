import 'direction.dart';

enum EnemyKind {
  /// Walks in straight lines, bounces off walls.
  patrol,

  /// Tries to reach the player using greedy 1-step pathing.
  chase,
}

class Enemy {
  const Enemy({
    required this.x,
    required this.y,
    required this.kind,
    required this.facing,
  });

  final int x;
  final int y;
  final EnemyKind kind;
  final Direction facing;

  Enemy copyWith({int? x, int? y, EnemyKind? kind, Direction? facing}) =>
      Enemy(
        x: x ?? this.x,
        y: y ?? this.y,
        kind: kind ?? this.kind,
        facing: facing ?? this.facing,
      );
}
