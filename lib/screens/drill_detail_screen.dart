import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/drill.dart';
import '../providers/favorites_provider.dart';
import '../widgets/offline_banner.dart';

class DrillDetailScreen extends StatelessWidget {
  const DrillDetailScreen({
    super.key,
    required this.drill,
    this.isOffline = false,
  });

  final Drill drill;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final saved = favorites.isFavorite(drill.id);
    final saving = favorites.isSaving(drill.id);
    final instructions = drill.displayInstructions;
    Future<void> toggleFavorite() async {
      await favorites.toggleFavorite(drill);
      if (context.mounted && favorites.error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(favorites.error!)));
      }
    }

    final favoriteAction = saved
        ? OutlinedButton.icon(
            onPressed: saving ? null : toggleFavorite,
            icon: const Icon(Icons.favorite_rounded),
            label: Text(saving ? 'Saving…' : 'Remove from favorites'),
          )
        : FilledButton.icon(
            onPressed: saving ? null : toggleFavorite,
            icon: const Icon(Icons.favorite_border_rounded),
            label: Text(saving ? 'Saving…' : 'Add to favorites'),
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Exercise Details')),
      body: Center(
        child: ConstrainedBox(
          // Use available tab width while preventing unbounded desktop content.
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // Detail pages receive the same cache state as their source screen.
              OfflineBanner(isOffline: isOffline),
              // Use the target muscle as the detail eyebrow instead of repeating the app-bar title.
              Text(
                drill.targetMusclesLabel.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                drill.displayTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
              ),
              const SizedBox(height: 20),
              Card(
                color: Theme.of(context).colorScheme.surface,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.ads_click_rounded,
                        label: 'Target muscles',
                        value: drill.targetMusclesLabel,
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        icon: Icons.fitness_center_rounded,
                        label: 'Equipment',
                        value: drill.equipmentLabel,
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        icon: Icons.accessibility_new_rounded,
                        label: 'Body parts',
                        value: drill.bodyParts.isEmpty
                            ? 'Not specified'
                            : drill.bodyParts.join(', '),
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        icon: Icons.bolt_rounded,
                        label: 'Secondary muscles',
                        value: drill.secondaryMuscles.isEmpty
                            ? 'Not specified'
                            : drill.secondaryMuscles.join(', '),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              favoriteAction,
              const SizedBox(height: 28),
              Text(
                'How to do it',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              if (instructions.isEmpty)
                const Text('No instructions available.'),
              for (var index = 0; index < instructions.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    color: Theme.of(context).colorScheme.surface,
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${index + 1}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                instructions[index],
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      height: 1.45,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                'EXERCISE DATA BY ASCENDAPI / EXERCISEDB FREE V1',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      letterSpacing: 0.7,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colors.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
                TextSpan(
                  text: value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Keep list and favorites navigation motion consistent and brief.
PageRoute<void> buildDrillDetailRoute({
  required Drill drill,
  required bool isOffline,
}) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (context, animation, secondaryAnimation) => DrillDetailScreen(
      drill: drill,
      isOffline: isOffline,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
