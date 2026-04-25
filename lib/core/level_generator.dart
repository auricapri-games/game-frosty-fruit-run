import 'dart:math';

import '../config/level_params.dart';
import 'cell.dart';
import 'direction.dart';
import 'enemy.dart';
import 'game_state.dart';

/// Builds a starting [GameState] for a phase with solvability guaranteed:
/// every spawned fruit is reachable from the player's start, the player
/// always has at least one neighbour floor, and enemies cannot start
/// adjacent to the player.
class LevelGenerator {
  const LevelGenerator();

  GameState generate(LevelParams params, {int? seed}) {
    final rng = Random(seed ?? 0);
    final w = params.width;
    final h = params.height;
    final grid = List<Cell>.filled(w * h, Cell.floor);

    // Border walls.
    for (var x = 0; x < w; x++) {
      grid[x] = Cell.wall;
      grid[(h - 1) * w + x] = Cell.wall;
    }
    for (var y = 0; y < h; y++) {
      grid[y * w] = Cell.wall;
      grid[y * w + (w - 1)] = Cell.wall;
    }

    // Sparse interior pillars (every 2,2). Keep pattern open enough to walk.
    for (var y = 2; y < h - 2; y += 2) {
      for (var x = 2; x < w - 2; x += 2) {
        if (rng.nextDouble() < params.wallDensity) {
          grid[y * w + x] = Cell.wall;
        }
      }
    }

    // Player starts at (1,1) — always free.
    final px = 1;
    final py = 1;
    grid[py * w + px] = Cell.floor;

    // Compute reachable floor tiles from (px,py) via BFS.
    final reachable = _bfsReachable(grid, w, h, px, py);

    // Place fruits — pick from reachable, avoid the player spawn square.
    final fruitCells = <int>[];
    final candidates = reachable.where((idx) => idx != py * w + px).toList()
      ..shuffle(rng);
    final fruitCount = params.fruitCount;
    for (var i = 0; i < fruitCount && i < candidates.length; i++) {
      grid[candidates[i]] = Cell.fruit;
      fruitCells.add(candidates[i]);
    }

    // Place enemies — only on reachable floor tiles, far from player.
    final enemies = <Enemy>[];
    final farCandidates = candidates
        .where((idx) {
          final ex = idx % w;
          final ey = idx ~/ w;
          final dx = (ex - px).abs();
          final dy = (ey - py).abs();
          return dx + dy >= 4 && grid[idx] == Cell.floor;
        })
        .toList()
      ..shuffle(rng);

    final dirs = Direction.values;
    for (var i = 0; i < params.enemyCount && i < farCandidates.length; i++) {
      final idx = farCandidates[i];
      final ex = idx % w;
      final ey = idx ~/ w;
      final isPatrol = (i % 2 == 0) || params.enemyCount < 2;
      enemies.add(
        Enemy(
          x: ex,
          y: ey,
          kind: isPatrol ? EnemyKind.patrol : EnemyKind.chase,
          facing: dirs[rng.nextInt(dirs.length)],
        ),
      );
    }

    return GameState(
      grid: grid,
      width: w,
      height: h,
      playerX: px,
      playerY: py,
      facing: Direction.right,
      enemies: enemies,
      fruitsRemaining: fruitCount.clamp(0, candidates.length),
      score: 0,
      phase: params.phase,
      tick: 0,
      isOver: false,
      didWin: false,
    );
  }

  /// BFS over floor cells from (sx,sy). Returns indices of reachable floors.
  List<int> _bfsReachable(List<Cell> grid, int w, int h, int sx, int sy) {
    final visited = List<bool>.filled(w * h, false);
    final queue = <int>[sy * w + sx];
    visited[sy * w + sx] = true;
    final out = <int>[];
    while (queue.isNotEmpty) {
      final idx = queue.removeAt(0);
      out.add(idx);
      final x = idx % w;
      final y = idx ~/ w;
      for (final d in Direction.values) {
        final nx = x + d.delta.dx;
        final ny = y + d.delta.dy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        final ni = ny * w + nx;
        if (visited[ni]) continue;
        if (grid[ni] != Cell.floor) continue;
        visited[ni] = true;
        queue.add(ni);
      }
    }
    return out;
  }
}
