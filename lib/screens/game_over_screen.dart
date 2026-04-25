import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../ds/app_colors.dart';
import '../widgets/game_card.dart';
import '../widgets/gradient_background.dart';
import 'gameplay_screen.dart';
import 'home_screen.dart';

class GameOverScreen extends StatelessWidget {
  const GameOverScreen({
    required this.score,
    required this.phase,
    super.key,
  });

  final int score;
  final int phase;

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: GameCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/sprites/inimigo_blob.png',
                      width: 100,
                      height: 100,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'GAME\nOVER',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.bungee(
                        color: AppColors.text,
                        fontSize: 36,
                        height: 1.0,
                        letterSpacing: 3,
                        shadows: [
                          Shadow(
                            color: AppColors.primary.withOpacity(0.6),
                            blurRadius: 18,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'SCORE  $score',
                      style: GoogleFonts.poppins(
                        color: AppColors.accent,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fase  $phase',
                      style: GoogleFonts.poppins(
                        color: AppColors.secondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'TENTAR DE NOVO',
                      icon: Icons.refresh_rounded,
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => GameplayScreen(phase: phase),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                          builder: (_) => const HomeScreen(),
                        ),
                        (_) => false,
                      ),
                      child: Text(
                        'Voltar ao início',
                        style: GoogleFonts.poppins(
                          color: AppColors.secondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
