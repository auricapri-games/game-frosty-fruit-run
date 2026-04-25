import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../widgets/game_card.dart';
import '../widgets/gradient_background.dart';
import 'gameplay_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  int _maxUnlocked = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _maxUnlocked = prefs.getInt('best_phase') ?? 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: AppColors.text,
          title: Text(
            'Selecionar Fase',
            style: GoogleFonts.bungee(color: AppColors.text, fontSize: 20),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: 12,
              itemBuilder: (_, i) {
                final phase = i + 1;
                final unlocked = phase <= _maxUnlocked + 1;
                return _PhaseTile(
                  phase: phase,
                  unlocked: unlocked,
                  onTap: unlocked
                      ? () => Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => GameplayScreen(phase: phase),
                            ),
                          )
                      : null,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PhaseTile extends StatelessWidget {
  const _PhaseTile({
    required this.phase,
    required this.unlocked,
    required this.onTap,
  });

  final int phase;
  final bool unlocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: GameCard(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: unlocked
                ? Text(
                    '$phase',
                    style: GoogleFonts.bungee(
                      color: AppColors.text,
                      fontSize: 22,
                    ),
                  )
                : const Icon(
                    Icons.lock_rounded,
                    color: AppColors.secondary,
                    size: 26,
                  ),
          ),
        ),
      ),
    );
  }
}
