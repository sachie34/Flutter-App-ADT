import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/drill_provider.dart';
import '../widgets/drill_card.dart';
import 'drill_detail_screen.dart';
import 'favorites_screen.dart';

class DrillListScreen extends StatelessWidget {
  const DrillListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DrillProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('GymBench Exercises'), actions: [
        IconButton(
            tooltip: 'Favorites',
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const FavoritesScreen()))),
      ]),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Exercise data by AscendAPI / ExerciseDB Free V1'),
          ),
          Expanded(child: _buildContent(state)),
        ],
      ),
    );
  }

  Widget _buildContent(DrillProvider state) {
    if (state.isLoading) {
      return const Center(
          child:
              CircularProgressIndicator(semanticsLabel: 'Loading exercises'));
    }
    if (state.error != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(state.error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                  onPressed: state.loadDrills, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (state.drills.isEmpty) {
      return const Center(child: Text('No exercises available.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: state.drills.length,
      itemBuilder: (context, index) => DrillCard(
          drill: state.drills[index],
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => DrillDetailScreen(drill: state.drills[index])))),
    );
  }
}
