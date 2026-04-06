import 'package:flutter/material.dart';

import 'screens/welcome_screen.dart';

void main() {
  runApp(const CoireApp());
}

class CoireApp extends StatelessWidget {
  const CoireApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFF0D9488);

    return MaterialApp(
      title: 'Coire',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}
