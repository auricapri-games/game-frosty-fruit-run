import 'package:flutter/material.dart';

import 'ds/app_colors.dart';

void main() {
  runApp(const GameFrostyFruitRunApp());
}

class GameFrostyFruitRunApp extends StatelessWidget {
  const GameFrostyFruitRunApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Frosty Fruit Run',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text(
            'Frosty Fruit Run — building...',
            style: TextStyle(color: AppColors.text, fontSize: 22),
          ),
        ),
      ),
    );
  }
}
