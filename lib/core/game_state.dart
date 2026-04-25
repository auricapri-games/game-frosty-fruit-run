import 'cell.dart';
import 'direction.dart';
import 'enemy.dart';

/// Immutable snapshot of the game world at a given tick.
class GameState {
  const GameState({
    required this.grid,
    required this.width,
    required this.height,
    required this.playerX,
    required this.playerY,
    required this.facing,
    required this.enemies,
    required this.fruitsRemaining,
    required this.score,
    required this.phase,
    required this.tick,
    required this.isOver,
    required this.didWin,
  });

  /// Row-major grid: index = y * width + x.
  final List<Cell> grid;
  final int width;
  final int height;
  final int playerX;
  final int playerY;
  final Direction facing;
  final List<Enemy> enemies;
  final int fruitsRemaining;
  final int score;
  final int phase;

  /// Number of ticks since this phase began.
  final int tick;

  final bool isOver;

  /// True iff isOver due to all fruits collected (vs death).
  final bool didWin;

  Cell cellAt(int x, int y) {
    if (x < 0 || y < 0 || x >= width || y >= height) {
      return Cell.wall;
    }
    return grid[y * width + x];
  }

  GameState copyWith({
    List<Cell>? grid,
    int? playerX,
    int? playerY,
    Direction? facing,
    List<Enemy>? enemies,
    int? fruitsRemaining,
    int? score,
    int? phase,
    int? tick,
    bool? isOver,
    bool? didWin,
  }) =>
      GameState(
        grid: grid ?? this.grid,
        width: width,
        height: height,
        playerX: playerX ?? this.playerX,
        playerY: playerY ?? this.playerY,
        facing: facing ?? this.facing,
        enemies: enemies ?? this.enemies,
        fruitsRemaining: fruitsRemaining ?? this.fruitsRemaining,
        score: score ?? this.score,
        phase: phase ?? this.phase,
        tick: tick ?? this.tick,
        isOver: isOver ?? this.isOver,
        didWin: didWin ?? this.didWin,
      );
}
