import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/drill.dart';
import '../providers/favorites_provider.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.drill});

  final Drill drill;

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final isFavorite = favorites.isFavorite(drill.id);
    final isSaving = favorites.isSaving(drill.id);
    final colors = Theme.of(context).colorScheme;

    return IconButton(
      tooltip: isSaving
          ? 'Saving favorite'
          : isFavorite
              ? 'Remove ${drill.displayTitle} from favorites'
              : 'Add ${drill.displayTitle} to favorites',
      onPressed: isSaving
          ? null
          : () async {
              // Keep persistence errors visible while reusing the existing provider action.
              await favorites.toggleFavorite(drill);
              if (context.mounted && favorites.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(favorites.error!)),
                );
              }
            },
      icon: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isFavorite ? colors.tertiary : colors.onSurfaceVariant,
      ),
    );
  }
}
