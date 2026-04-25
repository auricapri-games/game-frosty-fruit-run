import 'cell.dart';
import 'direction.dart';
import 'enemy.dart';
import 'game_state.dart';

/// Pure-functional rule engine. Every method returns a new GameState; the
/// input is never mutated. UI binds this via a ValueNotifier.
class GameRules {
  const GameRules();

  /// Player attempts to step in [dir]. If the target tile is floor, player
  /// moves; if fruit, player moves and scores; otherwise (wall/ice) just
  /// updates facing.
  GameState move(GameState s, Direction dir) {
    if (s.isOver) return s;
    final nx = s.playerX + dir.delta.dx;
    final ny = s.playerY + dir.delta.dy;
    final target = s.cellAt(nx, ny);
    if (target == Cell.wall || target == Cell.ice) {
      // Just rotate facing — staying in place.
      return s.copyWith(facing: dir);
    }
    final newGrid = List<Cell>.from(s.grid);
    var newScore = s.score;
    var newFruits = s.fruitsRemaining;
    if (target == Cell.fruit) {
      newGrid[ny * s.width + nx] = Cell.floor;
      newScore += 10;
      newFruits = (newFruits - 1).clamp(0, 1 << 30);
    }
    final didWin = newFruits == 0;
    return s.copyWith(
      grid: newGrid,
      playerX: nx,
      playerY: ny,
      facing: dir,
      score: newScore,
      fruitsRemaining: newFruits,
      isOver: didWin,
      didWin: didWin,
    );
  }

  /// Player tries to place an ice block in front (in current facing). If the
  /// cell is floor and contains no enemy, place ice. If the cell is ice,
  /// melt it instead. Otherwise no-op.
  GameState toggleIce(GameState s) {
    if (s.isOver) return s;
    final tx = s.playerX + s.facing.delta.dx;
    final ty = s.playerY + s.facing.delta.dy;
    final target = s.cellAt(tx, ty);
    if (target == Cell.wall || target == Cell.fruit) return s;

    final hasEnemy = s.enemies.any((e) => e.x == tx && e.y == ty);

    final newGrid = List<Cell>.from(s.grid);
    final i = ty * s.width + tx;
    if (target == Cell.ice) {
      newGrid[i] = Cell.floor;
    } else if (target == Cell.floor && !hasEnemy) {
      newGrid[i] = Cell.ice;
    } else {
      return s;
    }
    return s.copyWith(grid: newGrid);
  }

  /// Advance enemies by one tick. Returns updated state with isOver=true if
  /// any enemy lands on or shares the player's tile.
  GameState tickEnemies(GameState s) {
    if (s.isOver) return s;
    final updated = <Enemy>[];
    var died = false;
    for (final e in s.enemies) {
      final next = _stepEnemy(e, s);
      updated.add(next);
      if (next.x == s.playerX && next.y == s.playerY) {
        died = true;
      }
    }
    if (!died) {
      for (final e in updated) {
        if (e.x == s.playerX && e.y == s.playerY) {
          died = true;
          break;
        }
      }
    }
    return s.copyWith(
      enemies: updated,
      tick: s.tick + 1,
      isOver: died ? true : s.isOver,
      didWin: died ? false : s.didWin,
    );
  }

  Enemy _stepEnemy(Enemy e, GameState s) {
    if (e.kind == EnemyKind.patrol) {
      // Try forward; if blocked, pick a random other allowed direction.
      final fx = e.x + e.facing.delta.dx;
      final fy = e.y + e.facing.delta.dy;
      if (_canEnemyEnter(s, fx, fy)) {
        return e.copyWith(x: fx, y: fy);
      }
      // Find first valid alternative — deterministic by enum order rotation.
      for (final d in Direction.values) {
        if (d == e.facing) continue;
        final nx = e.x + d.delta.dx;
        final ny = e.y + d.delta.dy;
        if (_canEnemyEnter(s, nx, ny)) {
          return e.copyWith(facing: d);
        }
      }
      return e;
    }
    // Chase — greedy: pick the neighbour minimizing manhattan distance.
    Direction? bestDir;
    var bestDist = 1 << 30;
    for (final d in Direction.values) {
      final nx = e.x + d.delta.dx;
      final ny = e.y + d.delta.dy;
      if (!_canEnemyEnter(s, nx, ny)) continue;
      final dist = (nx - s.playerX).abs() + (ny - s.playerY).abs();
      if (dist < bestDist) {
        bestDist = dist;
        bestDir = d;
      }
    }
    if (bestDir == null) return e;
    final nx = e.x + bestDir.delta.dx;
    final ny = e.y + bestDir.delta.dy;
    return e.copyWith(x: nx, y: ny, facing: bestDir);
  }

  bool _canEnemyEnter(GameState s, int x, int y) {
    final c = s.cellAt(x, y);
    if (c == Cell.wall || c == Cell.ice) return false;
    // Don't stack enemies on the same tile.
    return !s.enemies.any((e) => e.x == x && e.y == y);
  }
}
