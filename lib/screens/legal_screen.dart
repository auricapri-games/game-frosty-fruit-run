import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

/// Game-specific wrapper around the shared LegalScreen.
class LegalScreenLocal extends StatelessWidget {
  const LegalScreenLocal({super.key});

  @override
  Widget build(BuildContext context) =>
      const LegalScreen(gameName: 'Frosty Fruit Run');
}
