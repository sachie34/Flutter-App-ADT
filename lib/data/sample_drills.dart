import '../models/drill.dart';

const List<Drill> sampleDrills = <Drill>[
  Drill(
    id: 1,
    userId: 1,
    title: 'Barbell Bench Press',
    body:
        '4 sets of 8 reps with controlled eccentric and 2-second pause on chest.',
  ),
  Drill(
    id: 2,
    userId: 1,
    title: 'Incline Dumbbell Press',
    body:
        '3 sets of 10 reps. Keep shoulder blades retracted throughout each rep.',
  ),
  Drill(
    id: 11,
    userId: 2,
    title: 'Romanian Deadlift',
    body:
        '3 sets of 10 reps focusing on hip hinge and posterior chain tension.',
  ),
  Drill(
    id: 12,
    userId: 2,
    title: 'Barbell Back Squat',
    body:
        '4 sets of 6 reps at 80% 1RM with 2 minutes rest between working sets.',
  ),
  Drill(
    id: 21,
    userId: 3,
    title: 'Weighted Pull-Up',
    body: '5 sets of 5 reps from full dead hang to chin clearly over the bar.',
  ),
  Drill(
    id: 22,
    userId: 3,
    title: 'Chest-Supported Dumbbell Row',
    body:
        '3 sets of 12 reps with a 1-second squeeze at peak upper-back contraction.',
  ),
];
