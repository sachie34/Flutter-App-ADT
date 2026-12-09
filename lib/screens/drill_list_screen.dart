import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/drill.dart';
import '../providers/drill_provider.dart';
import '../widgets/drill_card.dart';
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
            icon: const Icon(Icons.favorite_border_rounded),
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
                final horizontalInset = constraints.maxWidth > 960
                    ? (constraints.maxWidth - 920) / 2
                    : 20.0;
                final listInset =
                    horizontalInset > 20 ? horizontalInset - 20 : 0.0;

                return RefreshIndicator(
                  onRefresh: state.loadDrills,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      // Reuse the provider's cache state; loading and cache behavior stay unchanged.
                      if (state.isFromCache)
                        SliverToBoxAdapter(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 920),
                              child: OfflineBanner(savedAt: state.savedAt),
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
                            title: 'No matching exercises',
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
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => DrillDetailScreen(
                                        drill: drill,
                                        isOffline: state.isFromCache,
                                        savedAt: state.savedAt,
                                      ),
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
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outline.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt_rounded, size: 18, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                'YOUR TRAINING LIBRARY',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Make every rep\ncount.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'Explore movements, learn the form, and build a stronger routine.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(Icons.fitness_center_rounded,
                  size: 17, color: colors.secondary),
              const SizedBox(width: 8),
              Text(
                '$exerciseCount ${exerciseCount == 1 ? 'exercise' : 'exercises'}',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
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
        Row(
          children: [
            Expanded(
              child: _buildDropdown(
                context,
                label: 'Muscle',
                allLabel: 'All muscles',
                value: selectedMuscle ?? '',
                options: muscles,
                onChanged: (value) => setState(
                    () => _selectedMuscle = value.isEmpty ? null : value),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildDropdown(
                context,
                label: 'Equipment',
                allLabel: 'All equipment',
                value: selectedEquipment ?? '',
                options: equipment,
                onChanged: (value) => setState(
                    () => _selectedEquipment = value.isEmpty ? null : value),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDropdown(
    BuildContext context, {
    required String label,
    required String allLabel,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      items: [
        DropdownMenuItem(value: '', child: Text(allLabel)),
        for (final option in options)
          DropdownMenuItem(
            value: option,
            child: Text(option, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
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
