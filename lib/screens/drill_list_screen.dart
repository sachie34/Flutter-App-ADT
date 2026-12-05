import 'package:flutter/material.dart';
import '../data/sample_drills.dart';
import '../widgets/drill_card.dart';

class DrillListScreen extends StatelessWidget {
  const DrillListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GymBench Drills'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: sampleDrills.length,
        itemBuilder: (BuildContext context, int index) {
          return DrillCard(drill: sampleDrills[index]);
        },
      ),
    );
  }
}
