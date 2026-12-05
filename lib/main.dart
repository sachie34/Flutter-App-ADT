import 'package:flutter/material.dart';
import 'screens/drill_list_screen.dart';

void main() {
  runApp(const GymBenchApp());
}

class GymBenchApp extends StatelessWidget {
  const GymBenchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymBench',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
        ),
      ),
      home: const DrillListScreen(),
    );
  }
}
