import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/drill_provider.dart';
import 'services/drill_repository.dart';
import 'screens/drill_list_screen.dart';

void main() {
  runApp(const GymBenchApp());
}

class GymBenchApp extends StatelessWidget {
  const GymBenchApp({super.key, this.repository});

  final DrillRepository? repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DrillProvider(repository: repository ?? DrillRepository())
        ..loadDrills(),
      child: MaterialApp(
        title: 'GymBench',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0D47A1),
          ),
        ),
        home: const DrillListScreen(),
      ),
    );
  }
}
