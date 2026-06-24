# math (iOS)

A native SwiftUI mental-math trainer for iPhone and iPad, built for fast arithmetic practice and quant interview prep, including the Optiver-style “80 in 8” benchmark.

Built with SwiftUI, MVVM, SwiftData, and modern iOS APIs.

## Features

- Timed arithmetic drills across addition, subtraction, multiplication, and division
- Mixed practice mode with configurable operation ranges
- Optiver-style 80-in-8 practice with deterministic generation
- Progress tracking and milestone unlocks
- Native custom numpad with hardware keyboard support
- Haptics, sound feedback, animations, and adaptive layouts
- Light mode, dark mode, Dynamic Type, and landscape quiz support

## Tech Stack

- Swift
- SwiftUI
- MVVM
- SwiftData
- `@Observable`
- Xcode 16
- iOS 17+

## Getting Started

1. Open `math.xcodeproj` in Xcode 16.
2. Select the `math` scheme.
3. Choose an iOS 17+ simulator or device.
4. Press `⌘R` to build and run.

## Project Structure

| Layer | Responsibility |
|---|---|
| App | `MathApp` configures the SwiftData `ModelContainer` and injects shared app state. |
| State | `AppState` manages preferences, shared settings, and persistence helpers. |
| Models | Includes value types for drills, milestones, configs, and SwiftData models for saved progress. |
| Services | Powers generation logic, deterministic Optiver practice, haptics, and sound. |
| ViewModels | Handles quiz flow, setup state, scoring, and results logic. |
| Views | Includes Home, Quiz, Results, Progress, Settings, and shared UI components. |

## Architecture

The app follows an MVVM structure with SwiftUI-first patterns:

- **Views** render the UI and bind to observable state
- **ViewModels** manage screen-specific behavior and drill flow
- **Services** contain generation, audio, and feedback logic
- **Models** represent persisted and in-memory domain data
- **AppState** provides shared preferences and cross-screen state

SwiftData is used for persistence, while transient quiz and session state stays in per-screen view models.

## Practice Modes

The app includes:

- Four core operations: addition, subtraction, multiplication, and division
- Multiple subtypes per operation for more targeted practice
- Mixed drills with single-operation or blended modes
- Deterministic Optiver-style sessions with seeded generation
- Detailed result breakdowns and milestone progress

## Native iOS Improvements

Compared with the original web implementation, this app includes several native enhancements:

- Custom SwiftUI numpad instead of the system keyboard
- Hardware keyboard support via `@FocusState` and `.onKeyPress`
- Haptic feedback for correct answers, mistakes, streaks, timeouts, and completion
- Generated audio feedback using `AVAudioEngine`
- Animated score counters, timer ring, answer feedback, shake effects, and celebration effects
- Full SwiftData-backed persistence for progress and statistics
- Better layout adaptation for iPhone, iPad, portrait, and landscape

## Notes

- Targets iOS 17 and later
- Built entirely in SwiftUI
- Uses a file-system-synchronized group in Xcode, so files under `math/` are compiled automatically

## Roadmap

- More drill presets
- More detailed analytics
- Exportable performance history
- Leaderboards or benchmark comparison
- Additional interview-specific training modes

## Contributing

Issues and pull requests are welcome. For major changes, please open an issue first to discuss the proposed update.

## License

Add your preferred license here, such as MIT.
