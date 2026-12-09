import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/drill_provider.dart';
import '../widgets/drill_card.dart';
import '../widgets/offline_banner.dart';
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
      body: SafeArea(
        top: false,
        child: state.isLoading
            ? const Center(
                child: CircularProgressIndicator(
                    semanticsLabel: 'Loading exercises'))
            : RefreshIndicator(
                onRefresh: state.loadDrills,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (state.isRefreshing)
                      const SliverToBoxAdapter(
                          child: LinearProgressIndicator(
                              semanticsLabel: 'Refreshing exercises')),
                    if (state.isFromCache)
                      SliverToBoxAdapter(
                          child: OfflineBanner(savedAt: state.savedAt)),
                    if (state.warning != null)
                      SliverToBoxAdapter(
                          child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(state.warning!))),
                    const SliverToBoxAdapter(
                        child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                                'Exercise data by AscendAPI / ExerciseDB Free V1'))),
                    if (state.error != null)
                      SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                              child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(state.error!,
                                      textAlign: TextAlign.center),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                      onPressed: state.loadDrills,
                                      child: const Text('Retry')),
                                ]),
                          )))
                    else if (state.drills.isEmpty)
                      const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: Text('No exercises available.')))
                    else
                      SliverList(
                          delegate:
                              SliverChildBuilderDelegate((context, index) {
                        final drill = state.drills[index];
                        return DrillCard(
                            drill: drill,
                            onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                    builder: (_) =>
                                        DrillDetailScreen(drill: drill))));
                      }, childCount: state.drills.length)),
                  ],
                ),
              ),
      ),
    );
  }
}
