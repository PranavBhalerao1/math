# math (iOS)

A native **SwiftUI** mental-math app — a timed arithmetic trainer aimed at
quant-finance interview prep (including the Optiver "80 in 8" benchmark).

Targets **iOS 17+**, built entirely in SwiftUI with the MVVM pattern, SwiftData
persistence, and `@Observable` view models.

## Open & run

1. Open `math.xcodeproj` in **Xcode 16** (the project uses a
   file-system–synchronized group, so every file under `math/` is compiled
   automatically — no manual target membership needed).
2. Select the **math** scheme and an iOS 17+ simulator.
3. Build & run (⌘R).

## Architecture

| Layer | Detail |
|---|---|
| **App** | `MathApp` wires the SwiftData `ModelContainer` and injects `AppState` via `.environment`. |
| **State** | `AppState` (shared singleton) holds preferences (UserDefaults) and persistence helpers. Ephemeral quiz state lives only in the per-screen view models. |
| **Models** | Value types (`GeneratedProblem`, `DrillMilestone`, `Milestone`, `OptiverQuestion`, practice configs) + SwiftData `@Model`s (`SessionRecord`, `MilestoneCompletion`). |
| **Services** | The math engine: `ProblemGenerator`, `Addition/Subtraction/Division/MultiplicationPractice`, the deterministic `OptiverGenerator` (+ `SeededRNG`), plus `HapticService` and `SoundService`. |
| **ViewModels** | `DrillViewModel` (the core drill loop), `OptiverViewModel`, and one setup VM per mode. |
| **Views** | `Home`, `Quiz`, `Results`, `Progress`, `Settings`, and `Shared` components/theme. |

## What was ported

Every generator and game rule is ported 1:1 from the web `lib/` and
`components/`:

- All four basic operations + the six addition subtypes, four subtraction
  subtypes, five division subtypes, and table-based multiplication.
- The mixed drill (single-op vs. blended) with per-op ranges.
- The full deterministic **Optiver 80-in-8** generator: seeded RNG, the
  category constraint solver, the scripted difficulty curve, plausibility-ranked
  distractors, and balanced answer positions.
- The exact scoring rule (`|parsed − answer| < 0.0001`), per-question cutoff,
  auto-advance, and results breakdown.
- The 339-entry milestone catalogue and Optiver badge derivation.

## Native enhancements (over the web app)

- Custom SwiftUI numpad (no system keyboard) with `@FocusState` + `.onKeyPress`
  hardware-keyboard capture.
- Haptics for correct / wrong / streak / timeout / completion.
- Synthesized tone feedback (`AVAudioEngine`, `.ambient` category → respects the
  silent switch). No binary audio assets are committed.
- Animated score counters, a `Circle`+`.trim` timer ring, a green-flash +
  spring checkmark on correct, a `.keyframeAnimator` shake on wrong, and a
  `TimelineView` confetti burst on completion.
- Landscape layout for the quiz (numpad moves to the side), Dynamic Type, and
  full dark/light mode.
- **Real** persistence with SwiftData (the web app only ever kept session state
  in memory), powering the Progress and Statistics screens.

See per-file `// NOTE:` comments for any place a web behaviour was adapted to a
native equivalent.
