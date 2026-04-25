import 'dart:async';
import 'dart:ui' as ui;

import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/level_params.dart';
import '../core/direction.dart';
import '../core/game_rules.dart';
import '../core/game_state.dart';
import '../core/level_generator.dart';
import '../ds/app_colors.dart';
import '../widgets/dpad_controls.dart';
import '../widgets/game_card.dart';
import '../widgets/gradient_background.dart';
import '../widgets/maze_painter.dart';
import '../widgets/sprite_loader.dart';
import 'game_over_screen.dart';
import 'level_complete_screen.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({required this.phase, super.key});

  final int phase;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  static const _rules = GameRules();
  static const _generator = LevelGenerator();

  late final ValueNotifier<GameState> _state;
  late LevelParams _params;
  Timer? _enemyTicker;
  Map<String, ui.Image?> _sprites = {};
  Map<String, ui.Image?> _fruitSprites = {};
  bool _spritesLoaded = false;
  final FocusNode _focus = FocusNode();
  bool _hasInteracted = false;
  bool _resolved = false;

  @override
  void initState() {
    super.initState();
    _params = LevelParams.fromPhase(widget.phase);
    _state = ValueNotifier(_generator.generate(_params, seed: widget.phase));
    _loadSprites();
    _startEnemyTicker();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  Future<void> _loadSprites() async {
    final main = await SpriteLoader.loadAll({
      'floor': 'assets/sprites/tile_floor.png',
      'wall': 'assets/sprites/tile_wall.png',
      'ice': 'assets/sprites/ice_block.png',
      'sorvete': 'assets/sprites/sorvete.png',
      'enemy': 'assets/sprites/inimigo_blob.png',
    });
    final fruits = await SpriteLoader.loadAll({
      'apple': 'assets/sprites/fruta_apple.png',
      'banana': 'assets/sprites/fruta_banana.png',
      'grape': 'assets/sprites/fruta_grape.png',
    });
    if (!mounted) return;
    setState(() {
      _sprites = main;
      _fruitSprites = fruits;
      _spritesLoaded = true;
    });
  }

  void _startEnemyTicker() {
    _enemyTicker?.cancel();
    _enemyTicker = Timer.periodic(
      Duration(milliseconds: _params.tickMillis),
      (_) {
        final next = _rules.tickEnemies(_state.value);
        _state.value = next;
        _maybeResolve(next);
      },
    );
  }

  void _onMove(Direction dir) {
    if (!_hasInteracted) {
      setState(() => _hasInteracted = true);
    }
    final next = _rules.move(_state.value, dir);
    _state.value = next;
    _maybeResolve(next);
  }

  void _onIce() {
    if (!_hasInteracted) {
      setState(() => _hasInteracted = true);
    }
    _state.value = _rules.toggleIce(_state.value);
  }

  Future<void> _maybeResolve(GameState s) async {
    if (!s.isOver || _resolved) return;
    _resolved = true;
    _enemyTicker?.cancel();
    final prefs = await SharedPreferences.getInstance();
    final bestScore = prefs.getInt('best_score') ?? 0;
    final bestPhase = prefs.getInt('best_phase') ?? 1;
    if (s.score > bestScore) await prefs.setInt('best_score', s.score);
    if (s.phase > bestPhase) await prefs.setInt('best_phase', s.phase);
    if (!mounted) return;
    if (s.didWin) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => LevelCompleteScreen(
            score: s.score,
            phase: s.phase,
          ),
        ),
      );
    } else {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => GameOverScreen(score: s.score, phase: s.phase),
        ),
      );
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent ev) {
    if (ev is! KeyDownEvent) return KeyEventResult.ignored;
    final k = ev.logicalKey;
    if (k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.keyW) {
      _onMove(Direction.up);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.keyS) {
      _onMove(Direction.down);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.keyA) {
      _onMove(Direction.left);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.keyD) {
      _onMove(Direction.right);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.enter) {
      _onIce();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _enemyTicker?.cancel();
    _focus.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: GradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                _Header(state: _state),
                Expanded(child: _GameBoard(
                  state: _state,
                  sprites: _sprites,
                  fruits: _fruitSprites,
                  loaded: _spritesLoaded,
                  showHint: !_hasInteracted,
                )),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12, top: 8),
                  child: DpadControls(
                    onMove: _onMove,
                    onIce: _onIce,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});

  final ValueNotifier<GameState> state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          AdaptiveBackButton(
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ValueListenableBuilder<GameState>(
              valueListenable: state,
              builder: (_, s, __) => GameCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Stat(
                      label: 'SCORE',
                      value: '${s.score}',
                      icon: Icons.star_rounded,
                      color: AppColors.accent,
                    ),
                    _Stat(
                      label: 'FASE',
                      value: '${s.phase}',
                      icon: Icons.flag_outlined,
                      color: AppColors.secondary,
                    ),
                    _Stat(
                      label: 'FRUTAS',
                      value: '${s.fruitsRemaining}',
                      icon: Icons.eco,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: AppColors.secondary,
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _GameBoard extends StatelessWidget {
  const _GameBoard({
    required this.state,
    required this.sprites,
    required this.fruits,
    required this.loaded,
    required this.showHint,
  });

  final ValueNotifier<GameState> state;
  final Map<String, ui.Image?> sprites;
  final Map<String, ui.Image?> fruits;
  final bool loaded;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    if (!loaded) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ValueListenableBuilder<GameState>(
                valueListenable: state,
                builder: (_, s, __) {
                  return CustomPaint(
                    painter: MazePainter(
                      state: s,
                      sprites: sprites,
                      fruitSprites: fruits,
                    ),
                    size: Size.infinite,
                  );
                },
              ),
            ),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 350),
            opacity: showHint ? 1.0 : 0.0,
            child: const Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: _Hint(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) {
    return GameCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Text(
        'Use o D-PAD para mover · botão azul cria/derrete gelo',
        style: GoogleFonts.poppins(
          color: AppColors.text,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
