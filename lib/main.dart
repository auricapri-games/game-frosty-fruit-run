import 'package:flutter/material.dart';

import 'ds/app_colors.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const GameFrostyFruitRunApp());
}

class GameFrostyFruitRunApp extends StatelessWidget {
  const GameFrostyFruitRunApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Frosty Fruit Run',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          tertiary: AppColors.accent,
          surface: AppColors.background,
        ),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
