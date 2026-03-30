# BowArrowGame

A SwiftUI bow-and-arrow arcade game built with a clean MVVM architecture, localization, accessibility, and test coverage in mind.

## Architecture
This project follows MVVM (Model–View–ViewModel):
- Views are pure SwiftUI UI components and screens.
- ViewModels own game logic and state.
- Models are simple data structures used by the ViewModels.

## Folder Structure
- `BowArrowGame/App` – App entry point
- `BowArrowGame/Models` – Game data models
- `BowArrowGame/ViewModels` – View models (game logic + settings)
- `BowArrowGame/Views` – Screens
- `BowArrowGame/Views/Components` – Reusable SwiftUI components
- `BowArrowGame/Resources` – Assets, plist, localization
- `BowArrowGameTests` – Unit tests
- `BowArrowGameUITests` – UI tests

## Gameplay Screens
- Home screen with game title, Start, and Settings
- In-game HUD with Pause/Resume, Settings, and Back to Home
- Leaderboard screen for final scores

## Localization
The app ships with:
- English: `Resources/Localization/en.lproj/Localizable.strings`
- Spanish: `Resources/Localization/es.lproj/Localizable.strings`

## Accessibility
UI elements include accessibility labels and identifiers to support VoiceOver and UI testing.

## Testing
Run tests from Xcode or via CLI:

```bash
xcodebuild test -scheme BowArrowGame -destination 'platform=iOS Simulator,name=iPhone 15'
```

Unit tests live in `BowArrowGameTests` and UI tests in `BowArrowGameUITests`.

### Snapshot Tests
Snapshot tests use the `SnapshotTesting` Swift Package. The first run will fetch the package automatically in Xcode.
If you need to record new snapshots, set `isRecording = true` in the test temporarily.
