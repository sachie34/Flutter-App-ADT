# GymBench (`gym_bench`)

An offline-ready Android workout and drill reference application built with **Flutter** and **Dart (Material 3)**.

## Day 1 Milestone Progress

- **App Name:** GymBench (`gym_bench`)
- **Problem & Target Users:** Lifters and DYCI student-athletes frequently train in gyms with weak or zero mobile signal and need quick access to structured exercise cues and routine tracks.
- **Chosen Public API:** ExerciseDB Free V1 (`https://oss.exercisedb.dev/api/v1/exercises?limit=20` — no API key required)
- **Current Build Scope (Day 1):**
  - Flutter project scaffolded (`pubspec.yaml`, `analysis_options.yaml`)
  - Initial `Drill` domain model (`lib/models/drill.dart`)
  - Reusable `DrillCard` Material 3 widget (`lib/widgets/drill_card.dart`)
  - `DrillListScreen` displaying sample hard-coded workout drills (`lib/screens/drill_list_screen.dart`)

## Exercise data

Exercise data is provided by **AscendAPI / ExerciseDB Free V1**.
Documentation: https://oss.exercisedb.dev/docs

The free dataset is for noncommercial use and requires attribution. The Day 2
repository loads an initial batch of 20 exercises; it does not yet paginate
through the entire catalog. GIF URLs are retained for future detail screens;
media is not downloaded or cached yet. Hive offline caching remains planned.
