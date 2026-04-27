## Project Overview
This project is a Flutter-based Data Structures and Algorithms (DSA) visualizer designed to demonstrate algorithm execution through step-by-step animations. It adopts a modular architecture that clearly separates business logic from the user interface. The system transforms algorithmic operations into visual representations such as bars and highlights, enabling users to better understand complex concepts through interactive learning.

## Features
Visual representation of DSA concepts using animations
Step-by-step execution with playback controls
Adjustable execution speed (0.5x to 3x)
Support for multiple algorithms:
Sorting: Bubble Sort, Selection Sort, Insertion Sort
Searching: Binary Search
Data Structures: Stack, Queue
Pseudocode synchronization with real-time step highlighting
Material 3-based user interface with light and dark theme support
Reset functionality and step navigation controls
Modular architecture ensuring separation of concerns between UI, logic, and state

## Architecture
The project follows a modular and layered architecture to ensure scalability, maintainability, and clarity of code structure.

Domain Layer: Contains core algorithm logic and data models
Data Layer: Manages algorithm data through a repository pattern
State Layer: Handles application state and controls visualization flow
UI Layer: Comprises screens and reusable widgets
Application Flow

User Action → Controller → Algorithm Step Processing → UI Update

## Technology Stack
Framework: Flutter
Programming Language: Dart
Architecture Pattern: Modular (Layered Architecture)
State Management: ChangeNotifier
UI Design: Material 3

## What's Inside
- 6 algorithms: Bubble Sort, Selection Sort, Insertion Sort, Binary Search, Stack, Queue.
- Step-by-step playback (play/pause, step forward/back, reset, 0.5x – 3x speed).
- Animated bar / cell / stack / queue canvases that mirror the original Compose canvases.
- Material 3 purple theme with light & dark modes (mirrors `DSAVisualizerTheme`).
- Pseudocode panel with the current line highlighted.
- Configurable input array and search target.

## Run
```bash
flutter pub get
flutter run
```

## Project structure
```
lib/
├── main.dart
├── theme/             # Colors + Material 3 theme
├── domain/
│   ├── models.dart    # AlgorithmMeta, VisualizationState, registry
│   └── algorithms/    # Step generators (one per algorithm)
├── data/              # Repository
├── state/             # VisualizationController (ChangeNotifier)
├── screens/           # Home, Detail, Visualization
└── widgets/           # SortingCanvas, BinarySearchCanvas, StackCanvas
```

The design (colors, layout, copy, pseudocode, complexity badges, playback bar,
canvas drawing) matches the Android original exactly.
