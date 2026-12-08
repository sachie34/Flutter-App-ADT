import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'providers/favorites_provider.dart';
import 'services/favorites_repository.dart';

import 'providers/drill_provider.dart';
import 'services/drill_repository.dart';
import 'services/drill_cache.dart';
import 'screens/drill_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>(FavoritesRepository.boxName);
    final cacheBox = await Hive.openBox<String>(DrillCache.boxName);
    runApp(GymBenchApp(
      favoritesRepository: FavoritesRepository(box),
      repository: DrillRepository(cache: DrillCache(cacheBox)),
    ));
  } catch (_) {
    runApp(MaterialApp(
        home: Scaffold(
            body: Center(
                child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Could not open saved exercises.'),
        FilledButton(onPressed: main, child: const Text('Retry')),
      ],
    )))));
  }
}

class GymBenchApp extends StatelessWidget {
  const GymBenchApp({super.key, this.repository, this.favoritesRepository});

  final DrillRepository? repository;
  final FavoritesRepository? favoritesRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) =>
                DrillProvider(repository: repository ?? DrillRepository())
                  ..loadDrills()),
        ChangeNotifierProvider(
            create: (_) => FavoritesProvider(
                repository: favoritesRepository ??
                    FavoritesRepository(
                        Hive.box<String>(FavoritesRepository.boxName)))),
      ],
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
