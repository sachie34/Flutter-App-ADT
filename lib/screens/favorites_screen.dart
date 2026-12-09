import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/drill_card.dart';
import 'drill_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FavoritesProvider>();
    final favorites = state.favorites;
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: SafeArea(
        top: false,
        child: favorites.isEmpty
            ? const Center(
                child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                    'No favorites yet. Open an exercise and tap Add to favorites.',
                    textAlign: TextAlign.center),
              ))
            : ListView.builder(
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final drill = favorites[index];
                  return Column(
                    children: [
                      DrillCard(
                          drill: drill,
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  builder: (_) =>
                                      DrillDetailScreen(drill: drill)))),
                      TextButton.icon(
                        onPressed: state.isSaving(drill.id)
                            ? null
                            : () async {
                                await state.toggleFavorite(drill);
                                if (context.mounted && state.error != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(state.error!)));
                                }
                              },
                        icon: const Icon(Icons.favorite),
                        label: Text(state.isSaving(drill.id)
                            ? 'Saving…'
                            : 'Remove from favorites'),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
