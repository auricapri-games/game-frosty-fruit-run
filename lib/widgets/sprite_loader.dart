import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;

/// Loads asset PNGs into [ui.Image] objects suitable for Canvas.drawImage
/// / paintImage. Memoized so repeated calls return the same Future.
class SpriteLoader {
  SpriteLoader._();

  static final Map<String, Future<ui.Image>> _cache = {};

  static Future<ui.Image> load(String assetPath) {
    return _cache.putIfAbsent(assetPath, () async {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
      );
      final frame = await codec.getNextFrame();
      return frame.image;
    });
  }

  static Future<Map<String, ui.Image>> loadAll(Map<String, String> map) async {
    final out = <String, ui.Image>{};
    for (final entry in map.entries) {
      out[entry.key] = await load(entry.value);
    }
    return out;
  }
}
