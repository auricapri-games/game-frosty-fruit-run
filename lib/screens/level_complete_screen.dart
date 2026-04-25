import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../ds/app_colors.dart';
import '../widgets/game_card.dart';
import '../widgets/gradient_background.dart';
import 'gameplay_screen.dart';
import 'home_screen.dart';

class LevelCompleteScreen extends StatelessWidget {
  const LevelCompleteScreen({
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
                      'assets/sprites/sorvete.png',
                      width: 110,
                      height: 132,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'FASE $phase\nCONCLUÍDA!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.bungee(
                        color: AppColors.text,
                        fontSize: 28,
                        height: 1.05,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const StarRating(rating: 3, maxStars: 3, starSize: 28),
                    const SizedBox(height: 12),
                    Text(
                      'SCORE  $score',
                      style: GoogleFonts.poppins(
                        color: AppColors.accent,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'PROXIMA FASE',
                      icon: Icons.fast_forward_rounded,
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => GameplayScreen(phase: phase + 1),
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
