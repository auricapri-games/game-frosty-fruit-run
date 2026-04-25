import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/cell.dart';
import '../core/game_state.dart';

/// CustomPainter that draws the grid: floor/wall tiles, ice blocks,
/// fruits, enemies, and the sorvete player. Sprite ImageProviders are
/// resolved by the parent widget and passed in.
class MazePainter extends CustomPainter {
  MazePainter({
    required this.state,
    required this.sprites,
    required this.fruitSprites,
  });

  final GameState state;

  /// Map of sprite key -> resolved ui.Image. Keys: 'floor', 'wall',
  /// 'ice', 'sorvete', 'enemy'.
  final Map<String, ui.Image?> sprites;

  /// Per-cell-index -> fruit sprite ui.Image (so each fruit type stays
  /// stable). Keys: 'apple', 'banana', 'grape'.
  final Map<String, ui.Image?> fruitSprites;

  static const _fruitTypes = ['apple', 'banana', 'grape'];

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / state.width;
    final cellH = size.height / state.height;
    final cell = cellW < cellH ? cellW : cellH;
    final offX = (size.width - cell * state.width) / 2;
    final offY = (size.height - cell * state.height) / 2;

    // 1. Floor everywhere first.
    for (var y = 0; y < state.height; y++) {
      for (var x = 0; x < state.width; x++) {
        final rect = Rect.fromLTWH(
          offX + x * cell,
          offY + y * cell,
          cell,
          cell,
        );
        final c = state.cellAt(x, y);
        _drawTile(canvas, rect, sprites['floor']);
        if (c == Cell.wall) {
          _drawTile(canvas, rect, sprites['wall']);
        } else if (c == Cell.ice) {
          _drawTile(canvas, rect, sprites['ice']);
        } else if (c == Cell.fruit) {
          // Pick fruit sprite deterministically by tile index.
          final fk = _fruitTypes[(y * state.width + x) % _fruitTypes.length];
          final spr = fruitSprites[fk];
          if (spr != null) {
            _drawCenteredSprite(canvas, rect, spr, scale: 0.6);
          } else {
            final paint = Paint()..color = const Color(0xFFFFB703);
            canvas.drawCircle(rect.center, cell * 0.25, paint);
          }
        }
      }
    }

    // 2. Enemies.
    for (final e in state.enemies) {
      final rect = Rect.fromLTWH(
        offX + e.x * cell,
        offY + e.y * cell,
        cell,
        cell,
      );
      final spr = sprites['enemy'];
      if (spr != null) {
        _drawCenteredSprite(canvas, rect, spr, scale: 0.85);
      }
    }

    // 3. Player on top.
    final pRect = Rect.fromLTWH(
      offX + state.playerX * cell,
      offY + state.playerY * cell,
      cell,
      cell,
    );
    final pSpr = sprites['sorvete'];
    if (pSpr != null) {
      _drawCenteredSprite(canvas, pRect, pSpr, scale: 0.92);
    }
  }

  void _drawTile(Canvas canvas, Rect rect, ui.Image? img) {
    if (img == null) {
      final paint = Paint()..color = const Color(0xFF023E8A);
      canvas.drawRect(rect, paint);
      return;
    }
    paintImage(
      canvas: canvas,
      rect: rect,
      image: img,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
    );
  }

  void _drawCenteredSprite(
    Canvas canvas,
    Rect rect,
    ui.Image img, {
    double scale = 0.9,
  }) {
    final w = rect.width * scale;
    final h = rect.height * scale * (img.height / img.width);
    final cx = rect.center.dx - w / 2;
    final cy = rect.center.dy - h / 2;
    final dst = Rect.fromLTWH(cx, cy, w, h);
    paintImage(
      canvas: canvas,
      rect: dst,
      image: img,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(covariant MazePainter old) {
    return old.state != state;
  }
}
