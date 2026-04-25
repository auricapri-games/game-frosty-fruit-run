/// Cardinal direction. The sorvete and enemies move on a 4-direction grid.
enum Direction {
  up,
  down,
  left,
  right;

  /// Delta on (x, y) for one step in this direction.
  ({int dx, int dy}) get delta {
    switch (this) {
      case Direction.up:
        return (dx: 0, dy: -1);
      case Direction.down:
        return (dx: 0, dy: 1);
      case Direction.left:
        return (dx: -1, dy: 0);
      case Direction.right:
        return (dx: 1, dy: 0);
    }
  }
}
