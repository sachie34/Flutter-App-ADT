import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/drill.dart';
import '../providers/drill_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/drill_card.dart';
import '../widgets/favorite_button.dart';
import '../widgets/offline_banner.dart';
import 'drill_detail_screen.dart';
import 'favorites_screen.dart';

class DrillListScreen extends StatefulWidget {
  const DrillListScreen({super.key});

  @override
  State<DrillListScreen> createState() => _DrillListScreenState();
}

class _DrillListScreenState extends State<DrillListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedMuscle;
  String? _selectedEquipment;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DrillProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final favoriteCount = favorites.favorites.length;
    final muscles =
        _availableValues(state.drills, (drill) => drill.targetMuscles);
    final equipment =
        _availableValues(state.drills, (drill) => drill.equipments);
    final selectedMuscle =
        muscles.contains(_selectedMuscle) ? _selectedMuscle : null;
    final selectedEquipment =
        equipment.contains(_selectedEquipment) ? _selectedEquipment : null;
    final search = _searchController.text.trim().toLowerCase();
    final visibleDrills = state.drills.where((drill) {
      final matchesSearch = search.isEmpty ||
          drill.title.toLowerCase().contains(search) ||
          drill.body.toLowerCase().contains(search) ||
          drill.targetMuscles.join(' ').toLowerCase().contains(search) ||
          drill.equipments.join(' ').toLowerCase().contains(search);
      final matchesMuscle = selectedMuscle == null ||
          drill.targetMuscles.contains(selectedMuscle);
      final matchesEquipment = selectedEquipment == null ||
          drill.equipments.contains(selectedEquipment);
      return matchesSearch && matchesMuscle && matchesEquipment;
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('GymBench Exercises'),
        actions: [
          IconButton(
            tooltip: 'Favorites',
            icon: Badge(
              isLabelVisible: favoriteCount > 0,
              label: Text(favoriteCount > 99 ? '99+' : '$favoriteCount'),
              child: const Icon(Icons.favorite_border_rounded),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const FavoritesScreen(),
              ),
            ),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Loading exercises',
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                // Let the list grow on wide tabs while capping desktop line length.
                const maxContentWidth = 960.0;
                final horizontalInset =
                    constraints.maxWidth > maxContentWidth + 40
                        ? (constraints.maxWidth - maxContentWidth) / 2
                        : 20.0;
                final listInset =
                    horizontalInset > 20 ? horizontalInset - 20 : 0.0;

                return RefreshIndicator(
                  onRefresh: state.loadDrills,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      // Keep the banner mounted so its visibility can animate with cache state.
                      SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints:
                                const BoxConstraints(maxWidth: maxContentWidth),
                            child: OfflineBanner(
                              isOffline: state.isFromCache,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                              horizontalInset, 8, horizontalInset, 20),
                          child: _buildHeader(context, state.drills.length),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                              horizontalInset, 0, horizontalInset, 16),
                          child: _buildFilters(context, muscles, equipment),
                        ),
                      ),
                      if (state.isRefreshing)
                        const SliverToBoxAdapter(
                          child: LinearProgressIndicator(
                            semanticsLabel: 'Refreshing exercises',
                          ),
                        ),
                      if (state.warning != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                                horizontalInset, 0, horizontalInset, 12),
                            child: Text(state.warning!),
                          ),
                        ),
                      if (state.error != null)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildMessage(
                            context,
                            icon: Icons.cloud_off_rounded,
                            title: state.error!,
                            action: FilledButton.icon(
                              onPressed: state.loadDrills,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Retry'),
                            ),
                          ),
                        )
                      else if (state.drills.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildMessage(
                            context,
                            icon: Icons.search_off_rounded,
                            title: 'No exercises available.',
                            subtitle: 'Pull down to try again.',
                          ),
                        )
                      else if (visibleDrills.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildMessage(
                            context,
                            icon: Icons.filter_alt_off_rounded,
                            // Keep no-results feedback clear for search and filters alike.
                            title: 'No exercises match your search',
                            subtitle:
                                'Try another search or clear the filters.',
                            action: TextButton(
                              onPressed: _clearFilters,
                              child: const Text('Clear filters'),
                            ),
                          ),
                        )
                      else ...[
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                                horizontalInset, 0, horizontalInset, 4),
                            child: Text(
                              'Showing ${visibleDrills.length} of ${state.drills.length} exercises',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: listInset),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final drill = visibleDrills[index];
                                return DrillCard(
                                  drill: drill,
                                  // Keep favorite toggling available without opening details.
                                  trailing: FavoriteButton(drill: drill),
                                  onTap: () => Navigator.of(context).push(
                                    buildDrillDetailRoute(
                                      drill: drill,
                                      isOffline: state.isFromCache,
                                    ),
                                  ),
                                );
                              },
                              childCount: visibleDrills.length,
                            ),
                          ),
                        ),
                      ],
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                              horizontalInset, 20, horizontalInset, 28),
                          child: Text(
                            'EXERCISE DATA BY ASCENDAPI / EXERCISEDB FREE V1',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  letterSpacing: 0.8,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildHeader(BuildContext context, int exerciseCount) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outline.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final libraryLabel = Row(
                children: [
                  Icon(Icons.bolt_rounded, size: 18, color: colors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'YOUR TRAINING LIBRARY',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                    ),
                  ),
                ],
              );
              final exerciseCountLabel = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fitness_center_rounded,
                      size: 16, color: colors.secondary),
                  const SizedBox(width: 6),
                  Text(
                    '$exerciseCount ${exerciseCount == 1 ? 'exercise' : 'exercises'}',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              );

              if (constraints.maxWidth < 340) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    libraryLabel,
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.fitness_center_rounded,
                            size: 16, color: colors.secondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '$exerciseCount ${exerciseCount == 1 ? 'exercise' : 'exercises'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: libraryLabel),
                  const SizedBox(width: 8),
                  exerciseCountLabel,
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          // Scale the one-line headline down on narrow phones instead of wrapping awkwardly.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Make every rep count.',
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Explore movements, learn the form, and build a stronger routine.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.35,
                ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(
    BuildContext context,
    List<String> muscles,
    List<String> equipment,
  ) {
    final colors = Theme.of(context).colorScheme;
    final selectedMuscle =
        muscles.contains(_selectedMuscle) ? _selectedMuscle : null;
    final selectedEquipment =
        equipment.contains(_selectedEquipment) ? _selectedEquipment : null;

    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search exercises, muscles, equipment',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide:
                  BorderSide(color: colors.outline.withValues(alpha: 0.45)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Horizontal chips make filter choices visible and quick to reach.
        _buildFilterChips(
          context,
          heading: 'Muscle',
          options: muscles,
          selected: selectedMuscle,
          onSelected: (value) => setState(() => _selectedMuscle = value),
        ),
        const SizedBox(height: 4),
        _buildFilterChips(
          context,
          heading: 'Equipment',
          options: equipment,
          selected: selectedEquipment,
          onSelected: (value) => setState(() => _selectedEquipment = value),
        ),
      ],
    );
  }

  Widget _buildFilterChips(
    BuildContext context, {
    required String heading,
    required List<String> options,
    required String? selected,
    required ValueChanged<String?> onSelected,
  }) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              heading.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: selected == null,
                    showCheckmark: false,
                    onSelected: (_) => onSelected(null),
                  ),
                  for (final option in options)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: FilterChip(
                        label: Text(option),
                        selected: selected == option,
                        showCheckmark: false,
                        onSelected: (isSelected) =>
                            onSelected(isSelected ? option : null),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? action,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: colors.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        ),
      ),
    );
  }

  List<String> _availableValues(
    List<Drill> drills,
    List<String> Function(Drill) selector,
  ) {
    final values = drills
        .expand(selector)
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return values;
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedMuscle = null;
      _selectedEquipment = null;
    });
  }
}
