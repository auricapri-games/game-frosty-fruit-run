import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../widgets/gradient_background.dart';
import 'legal_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sound = true;
  bool _music = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _sound = prefs.getBool('sound_on') ?? true;
      _music = prefs.getBool('music_on') ?? true;
    });
  }

  Future<void> _setSound(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_on', v);
    if (!mounted) return;
    setState(() => _sound = v);
  }

  Future<void> _setMusic(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('music_on', v);
    if (!mounted) return;
    setState(() => _music = v);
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
            'Ajustes',
            style: GoogleFonts.bungee(color: AppColors.text, fontSize: 22),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            children: [
              SettingsToggle(
                label: 'Som',
                value: _sound,
                onChanged: _setSound,
              ),
              SettingsToggle(
                label: 'Música',
                value: _music,
                onChanged: _setMusic,
              ),
              const SizedBox(height: 8),
              const LocalStorageNotice(),
              const SizedBox(height: 8),
              LegalLink(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LegalScreenLocal(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
