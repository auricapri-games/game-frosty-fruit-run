/// Parameters that scale the difficulty of one phase. Increasing phase number
/// produces denser walls, more enemies, and more fruits.
class LevelParams {
  const LevelParams({
    required this.phase,
    required this.width,
    required this.height,
    required this.enemyCount,
    required this.fruitCount,
    required this.wallDensity,
    required this.tickMillis,
  });

  /// 1-indexed phase number. Used as RNG seed input by the generator.
  final int phase;

  /// Grid width in tiles.
  final int width;

  /// Grid height in tiles.
  final int height;

  /// Number of enemies on the board.
  final int enemyCount;

  /// Number of fruits to collect.
  final int fruitCount;

  /// Probability (0..1) that an interior even-coord cell becomes a wall.
  final double wallDensity;

  /// Milliseconds between enemy ticks. Smaller = faster enemies.
  final int tickMillis;

  /// Build a LevelParams whose difficulty scales with phase.
  factory LevelParams.fromPhase(int phase) {
    final p = phase < 1 ? 1 : phase;
    final width = 11;
    final height = 9;
    final enemyCount = (1 + (p ~/ 2)).clamp(1, 4);
    final fruitCount = (4 + p).clamp(4, 14);
    final wallDensity = (0.35 + p * 0.03).clamp(0.0, 0.6);
    final tickMillis = (700 - p * 35).clamp(280, 700);
    return LevelParams(
      phase: p,
      width: width,
      height: height,
      enemyCount: enemyCount,
      fruitCount: fruitCount,
      wallDensity: wallDensity,
      tickMillis: tickMillis,
    );
  }
}
