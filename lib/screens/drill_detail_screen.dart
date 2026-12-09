import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/drill.dart';
import '../providers/favorites_provider.dart';

class DrillDetailScreen extends StatelessWidget {
  const DrillDetailScreen({super.key, required this.drill});
  final Drill drill;

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final saved = favorites.isFavorite(drill.id);
    final saving = favorites.isSaving(drill.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Exercise Details')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(drill.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Text('Target muscles: ${drill.targetMusclesLabel}'),
            Text(
                'Secondary muscles: ${drill.secondaryMuscles.isEmpty ? "Not specified" : drill.secondaryMuscles.join(", ")}'),
            Text(
                'Body parts: ${drill.bodyParts.isEmpty ? "Not specified" : drill.bodyParts.join(", ")}'),
            Text('Equipment: ${drill.equipmentLabel}'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: saving
                  ? null
                  : () async {
                      await favorites.toggleFavorite(drill);
                      if (context.mounted && favorites.error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(favorites.error!)));
                      }
                    },
              icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
              label: Text(saving
                  ? 'Saving…'
                  : saved
                      ? 'Remove from favorites'
                      : 'Add to favorites'),
            ),
            const SizedBox(height: 24),
            Text('Instructions', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (drill.instructions.isEmpty)
              const Text('No instructions available.'),
            for (final instruction in drill.instructions)
              Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(instruction)),
            const Text('Exercise data by AscendAPI / ExerciseDB Free V1'),
          ],
        ),
      ),
    );
  }
}
