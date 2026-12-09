import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/drill_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/drill_card.dart';
import '../widgets/favorite_button.dart';
import '../widgets/offline_banner.dart';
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
      body: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              // Favorites use the same cache status as the exercise list.
              child: OfflineBanner(isOffline: drills.isFromCache),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                // Match the reading width used by the exercise and detail screens.
                constraints: const BoxConstraints(maxWidth: 600),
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
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'No favorites yet - tap the heart on an exercise',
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
                          return DrillCard(
                            drill: drill,
                            onTap: () => Navigator.of(context).push(
                              buildDrillDetailRoute(
                                drill: drill,
                                isOffline: drills.isFromCache,
                              ),
                            ),
                            // A filled heart removes this saved exercise in place.
                            trailing: FavoriteButton(drill: drill),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
