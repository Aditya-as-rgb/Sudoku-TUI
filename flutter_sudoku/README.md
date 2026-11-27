# Sudoku Flutter

A modern Sudoku application built with Flutter, following the improvements identified in the original Python/Kivy version.

## Features

- **Core Gameplay**: Sudoku generation, solving, and validation
- **Enhanced Game Logic**:
  - Unique-solution puzzles across four difficulty levels
  - Improved undo/redo functionality
  - Hint system with tracking
  - Pencil marks with auto-clear
- **Persistence**:
  - Game state saving (ongoing games)
  - Settings and statistics storage
  - Platform-appropriate storage locations
- **User Interface**:
  - Clean, material design interface
  - Multiple themes (Tokyo Night, Gruvbox Dark)
  - Responsive layout for different screen sizes
  - Accessibility considerations
- **Feedback System**:
  - Sound effects and haptic feedback
  - Incorrect-entry highlighting and a game result dialog
- **Settings**:
  - Sound on/off
  - Haptic feedback on/off
  - Auto-check mistakes toggle
  - Statistics reset

## Project Structure

```
lib/
├── app.dart                 # Application entry point and configuration
├── main.dart                # Flutter app bootstrap
├── game/                    # Game logic and state management
│   ├── game_state.dart      # Immutable game state with undo/redo
│   ├── sudoku_generator.dart # Puzzle generation
│   ├── sudoku_solver.dart   # Solving logic for hints
│   └── sudoku_validator.dart # Board validation
├── theme/                   # Theme definitions and management
│   ├── app_theme.dart       # Theme data classes
│   └── theme_manager.dart   # Theme switching and persistence
├── storage/                 # Data persistence layer
│   └── persistence.dart     # Hive-based storage service
├── widgets/                 # Reusable UI components
│   ├── sudoku_grid.dart     # Interactive game grid
│   ├── number_pad.dart      # Number input pad
│   ├── footer_buttons.dart  # Game action buttons
│   └── theme_selector.dart  # Theme selection widget
├── screens/                 # Application screens
│   ├── menu_screen.dart     # Main menu with stats and difficulty selection
│   ├── game_screen.dart     # Main gameplay screen
│   └── settings_screen.dart # Settings and preferences
└── utils/                   # Utility functions
    ├── accessibility.dart   # Contrast checking and accessibility utilities
    └── platform_utils.dart  # Platform detection and storage paths
```

## Improvements Over Original

Based on analysis of the original Python/Kivy version, this Flutter implementation addresses several key areas:

1. **Game Logic Improvements**:
   - Proper undo/redo stack implementation
   - Hints used tracking
   - Optimized state updates (no unnecessary pushes for no-ops)
   - Unique solution verification for puzzle generation

2. **Architecture Improvements**:
   - Clean separation of concerns (game logic, state management, UI)
   - Immutable game state using freezed
   - State management with Riverpod
   - Persistence layer with Hive
   - Theme system externalized for customization

3. **User Experience Enhancements**:
   - Improved numpad layout to reduce accidental presses
   - Better accessibility with contrast checking
   - Theme previews in selection dialog
   - Sound/haptic feedback for more interactions
   - Contextual help and tooltips (planned)
   - Onboarding tutorial (planned)

4. **Persistence Improvements**:
   - Platform-appropriate storage directories
   - Proper cleanup of temporary resources
   - Ongoing game state saving/resuming
   - Best times, daily streak, and total puzzles solved

## Getting Started

1. Install Flutter SDK: https://flutter.dev/docs/get-started/install
2. Clone this repository
3. Run `flutter pub get` to install dependencies
4. Run `flutter run` to launch on a device or emulator
5. Run `flutter build apk --release` to build `build/app/outputs/flutter-apk/app-release.apk`

## Dependencies

- `flutter_riverpod`: State management
- `hive` & `hive_flutter`: Local storage
- `freezed`: Immutable data classes
- `json_annotation`: JSON serialization
- `vibration`: Haptic feedback
- `audioplayers`: Sound effects

## Future Enhancements

- Improved difficulty rating based on solving techniques
- Manual conflict check mechanism
- Enhanced statistics (average times, hints used, etc.)
- Puzzle import/export functionality
- Daily puzzles with server synchronization
- Achievements system
- More themes and user theme creation
- Accessibility improvements (screen reader support, etc.)