import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/drill_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/drill_card.dart';
import 'drill_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final drills = context.watch<DrillProvider>();
    final state = context.watch<FavoritesProvider>();
    final favorites = state.favorites;
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: favorites.isEmpty
              ? Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_border_rounded,
                            size: 48,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Your go-to moves, saved.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No favorites yet. Open an exercise and tap Add to favorites.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  height: 1.4,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 10, bottom: 24),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final drill = favorites[index];
                    Future<void> removeFavorite() async {
                      await state.toggleFavorite(drill);
                      if (context.mounted && state.error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(state.error!)),
                        );
                      }
                    }

                    return DrillCard(
                      drill: drill,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DrillDetailScreen(
                            drill: drill,
                            isOffline: drills.isFromCache,
                            savedAt: drills.savedAt,
                          ),
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: state.isSaving(drill.id)
                            ? 'Saving favorite'
                            : 'Remove ${drill.displayTitle} from favorites',
                        onPressed:
                            state.isSaving(drill.id) ? null : removeFavorite,
                        icon: Icon(
                          Icons.favorite_rounded,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
