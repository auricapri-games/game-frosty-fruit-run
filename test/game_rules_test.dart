import 'package:flutter_test/flutter_test.dart';
import 'package:game_frosty_fruit_run/config/level_params.dart';
import 'package:game_frosty_fruit_run/core/cell.dart';
import 'package:game_frosty_fruit_run/core/direction.dart';
import 'package:game_frosty_fruit_run/core/enemy.dart';
import 'package:game_frosty_fruit_run/core/game_rules.dart';
import 'package:game_frosty_fruit_run/core/game_state.dart';
import 'package:game_frosty_fruit_run/core/level_generator.dart';

const _rules = GameRules();
const _gen = LevelGenerator();

GameState _flatBoard({
  int width = 5,
  int height = 5,
  int playerX = 1,
  int playerY = 1,
  List<Enemy> enemies = const [],
  List<({int x, int y})> fruits = const [],
}) {
  final grid = List<Cell>.filled(width * height, Cell.floor);
  for (var x = 0; x < width; x++) {
    grid[x] = Cell.wall;
    grid[(height - 1) * width + x] = Cell.wall;
  }
  for (var y = 0; y < height; y++) {
    grid[y * width] = Cell.wall;
    grid[y * width + (width - 1)] = Cell.wall;
  }
  for (final f in fruits) {
    grid[f.y * width + f.x] = Cell.fruit;
  }
  return GameState(
    grid: grid,
    width: width,
    height: height,
    playerX: playerX,
    playerY: playerY,
    facing: Direction.right,
    enemies: enemies,
    fruitsRemaining: fruits.length,
    score: 0,
    phase: 1,
    tick: 0,
    isOver: false,
    didWin: fruits.isEmpty,
  );
}

void main() {
  group('GameRules.move', () {
    test('moves into floor', () {
      final s = _flatBoard();
      final next = _rules.move(s, Direction.right);
      expect(next.playerX, 2);
      expect(next.playerY, 1);
      expect(next.facing, Direction.right);
    });

    test('blocked by wall — only updates facing', () {
      final s = _flatBoard(playerX: 1, playerY: 1);
      final next = _rules.move(s, Direction.up);
      expect(next.playerX, 1);
      expect(next.playerY, 1);
      expect(next.facing, Direction.up);
    });

    test('collects fruit and scores', () {
      final s = _flatBoard(fruits: [(x: 2, y: 1)]);
      expect(s.fruitsRemaining, 1);
      final next = _rules.move(s, Direction.right);
      expect(next.score, 10);
      expect(next.fruitsRemaining, 0);
      expect(next.cellAt(2, 1), Cell.floor);
    });

    test('collecting last fruit ends with win', () {
      final s = _flatBoard(fruits: [(x: 2, y: 1)]);
      final next = _rules.move(s, Direction.right);
      expect(next.isOver, true);
      expect(next.didWin, true);
    });

    test('blocked by ice block — facing only', () {
      final s = _flatBoard();
      final iced = _rules.toggleIce(s);
      final next = _rules.move(iced, Direction.right);
      expect(next.playerX, 1);
      expect(next.facing, Direction.right);
    });

    test('no-op when game already over', () {
      final s = _flatBoard().copyWith(isOver: true);
      final next = _rules.move(s, Direction.right);
      expect(next.playerX, s.playerX);
    });
  });

  group('GameRules.toggleIce', () {
    test('places ice on floor in front of player', () {
      final s = _flatBoard();
      final next = _rules.toggleIce(s);
      expect(next.cellAt(2, 1), Cell.ice);
    });

    test('melts existing ice in front of player', () {
      final s = _flatBoard();
      final iced = _rules.toggleIce(s);
      expect(iced.cellAt(2, 1), Cell.ice);
      final melted = _rules.toggleIce(iced);
      expect(melted.cellAt(2, 1), Cell.floor);
    });

    test('cannot place over a wall', () {
      // Player at (1,1) facing up — (1,0) is a wall.
      final s = _flatBoard().copyWith(facing: Direction.up);
      final next = _rules.toggleIce(s);
      expect(next.cellAt(1, 0), Cell.wall);
    });

    test('cannot place onto an enemy', () {
      final s = _flatBoard(
        enemies: [
          const Enemy(
            x: 2,
            y: 1,
            kind: EnemyKind.patrol,
            facing: Direction.right,
          ),
        ],
      );
      final next = _rules.toggleIce(s);
      expect(next.cellAt(2, 1), Cell.floor);
    });
  });

  group('GameRules.tickEnemies', () {
    test('patrol enemy steps forward', () {
      final s = _flatBoard(
        enemies: [
          const Enemy(
            x: 2,
            y: 2,
            kind: EnemyKind.patrol,
            facing: Direction.right,
          ),
        ],
      );
      final next = _rules.tickEnemies(s);
      expect(next.enemies.first.x, 3);
      expect(next.tick, 1);
    });

    test('chase enemy reduces manhattan distance', () {
      final s = _flatBoard(
        playerX: 1,
        playerY: 1,
        enemies: [
          const Enemy(
            x: 3,
            y: 3,
            kind: EnemyKind.chase,
            facing: Direction.right,
          ),
        ],
      );
      final next = _rules.tickEnemies(s);
      final e = next.enemies.first;
      final d0 = (3 - 1).abs() + (3 - 1).abs();
      final d1 = (e.x - 1).abs() + (e.y - 1).abs();
      expect(d1 < d0, true);
    });

    test('enemy on player tile triggers game over', () {
      final s = _flatBoard(
        playerX: 2,
        playerY: 1,
        enemies: [
          const Enemy(
            x: 1,
            y: 1,
            kind: EnemyKind.chase,
            facing: Direction.right,
          ),
        ],
      );
      final next = _rules.tickEnemies(s);
      expect(next.isOver, true);
      expect(next.didWin, false);
    });

    test('ice block blocks enemy', () {
      // Player at (1,1) facing right ⇒ ice goes to (2,1). Patrol enemy at
      // (3,1) facing left tries to step to (2,1), should turn instead.
      final s = _flatBoard(
        enemies: [
          const Enemy(
            x: 3,
            y: 1,
            kind: EnemyKind.patrol,
            facing: Direction.left,
          ),
        ],
      );
      final iced = _rules.toggleIce(s);
      final next = _rules.tickEnemies(iced);
      expect(next.enemies.first.x, 3);
      expect(next.enemies.first.facing, isNot(Direction.left));
    });
  });

  group('LevelGenerator', () {
    test('generates a board for phase 1 with reachable fruits', () {
      final params = LevelParams.fromPhase(1);
      final state = _gen.generate(params, seed: 1);
      expect(state.width, params.width);
      expect(state.height, params.height);
      expect(state.fruitsRemaining, greaterThan(0));
      expect(state.playerX, 1);
      expect(state.playerY, 1);
    });

    test('phase scales enemy count and difficulty', () {
      final p1 = LevelParams.fromPhase(1);
      final p10 = LevelParams.fromPhase(10);
      expect(p10.enemyCount, greaterThan(p1.enemyCount));
      expect(p10.tickMillis, lessThan(p1.tickMillis));
    });

    test('every fruit lies on the BFS-reachable component', () {
      final params = LevelParams.fromPhase(3);
      final state = _gen.generate(params, seed: 42);
      final reach = _bfs(state);
      for (var y = 0; y < state.height; y++) {
        for (var x = 0; x < state.width; x++) {
          if (state.cellAt(x, y) == Cell.fruit) {
            expect(
              reach.contains(y * state.width + x),
              true,
              reason: 'fruit at ($x,$y) unreachable',
            );
          }
        }
      }
    });

    test('100 random seeds — generator never crashes and player free', () {
      for (var seed = 0; seed < 100; seed++) {
        final params = LevelParams.fromPhase(1 + seed % 8);
        final state = _gen.generate(params, seed: seed);
        expect(state.cellAt(state.playerX, state.playerY), Cell.floor);
        for (final e in state.enemies) {
          expect(state.cellAt(e.x, e.y), isNot(Cell.wall));
        }
      }
    });
  });

  test('fromPhase clamps low phase values', () {
    final p = LevelParams.fromPhase(0);
    expect(p.phase, 1);
  });
}

/// Local BFS over Cell.floor U Cell.fruit treating walls as blockers (mirror
/// of generator's reachability used to check fruit placement).
Set<int> _bfs(GameState s) {
  final visited = <int>{s.playerY * s.width + s.playerX};
  final queue = [s.playerY * s.width + s.playerX];
  while (queue.isNotEmpty) {
    final idx = queue.removeAt(0);
    final x = idx % s.width;
    final y = idx ~/ s.width;
    for (final d in Direction.values) {
      final nx = x + d.delta.dx;
      final ny = y + d.delta.dy;
      if (nx < 0 || ny < 0 || nx >= s.width || ny >= s.height) continue;
      final ni = ny * s.width + nx;
      if (visited.contains(ni)) continue;
      final c = s.cellAt(nx, ny);
      if (c == Cell.wall) continue;
      visited.add(ni);
      queue.add(ni);
    }
  }
  return visited;
}
