//
//  AdditionPracticeViewModel.swift
//  math
//
//  Setup + session orchestration for the addition practice screen. Ports the
//  configuration surface of `AdditionPracticePageClient.tsx` and produces a
//  configured `DrillViewModel`. The no-repeat context is derived from the
//  previous problem (its `subtype`), so the provider closure stays stateless.
//

import Foundation
import Observation

// MARK: - Duration Choice

/// Preset session lengths plus a custom option. Mirrors `DurationChoice`.
enum DurationChoice: Hashable {
    case preset(Int)
    case custom
}

// MARK: - Addition Practice View Model

@Observable
@MainActor
final class AdditionPracticeViewModel {

    // MARK: Mode

    var mode: AdditionMode = .facts

    // MARK: Facts config (defaults mirror the web client)

    var factsMin = 2
    var factsMax = 9
    var excludeZeroOne = false
    var excludeDoubles = false

    // MARK: 1-digit + 2-digit config

    var oneDigitMin = 2
    var oneDigitMax = 9
    var twoDigitMin = 10
    var twoDigitMax = 99

    // MARK: 2-digit + 2-digit config

    var twoPlusTwoMin = 10
    var twoPlusTwoMax = 99
    var favorCarrying = false

    // MARK: Mixed config

    var mixedEnabled: Set<AdditionSubtype> = Set(AdditionGenerator.mixedSubtypes)

    // MARK: Cutoff & duration

    var cutoffEnabled = true
    var cutoffSeconds: Double = 2
    var durationChoice: DurationChoice = .preset(60)
    var customDuration = 60

    /// Cutoff presets surfaced as quick buttons. Mirrors `CUTOFF_PRESETS`.
    let cutoffPresets: [Double] = [1.5, 2, 3, 5]
    /// Preset durations. Mirrors `PRESET_DURATIONS`.
    let durationPresets: [Int] = [60, 120, 180]

    // MARK: Derived

    /// The resolved session length in seconds.
    var effectiveDuration: Int {
        switch durationChoice {
        case let .preset(seconds): return seconds
        case .custom: return max(10, customDuration)
        }
    }

    /// Assembled config consumed by the generator. Mirrors `setupConfig`.
    var setup: AdditionSetupConfig {
        AdditionSetupConfig(
            mode: mode,
            durationSeconds: effectiveDuration,
            cutoffEnabled: cutoffEnabled,
            cutoffSeconds: cutoffSeconds,
            facts: AdditionFactsConfig(minAddend: factsMin, maxAddend: factsMax,
                                       excludeZeroOne: excludeZeroOne, excludeDoubles: excludeDoubles),
            oneDigitPlusTwoDigit: OneDigitPlusTwoDigitConfig(oneDigitMin: oneDigitMin, oneDigitMax: oneDigitMax,
                                                             twoDigitMin: twoDigitMin, twoDigitMax: twoDigitMax),
            twoDigitPlusTwoDigit: TwoDigitPlusTwoDigitConfig(minAddend: twoPlusTwoMin, maxAddend: twoPlusTwoMax,
                                                             favorCarrying: favorCarrying),
            mixed: MixedAdditionConfig(enabledSubtypes: AdditionGenerator.mixedSubtypes.filter { mixedEnabled.contains($0) })
        )
    }

    /// Estimated unique-problem pool for the preview. Mirrors `estimatedPool`.
    var estimatedPool: Int { AdditionGenerator.estimatePool(setup) }

    /// Whether the current setup can produce problems (Start button gate).
    var canStart: Bool { estimatedPool > 0 }

    // MARK: Drill construction

    /// Builds a `DrillViewModel` for the current setup.
    func makeDrill() -> DrillViewModel {
        let setup = self.setup
        let cutoff = cutoffEnabled ? cutoffSeconds : nil

        let config = DrillConfig(
            durationSeconds: setup.durationSeconds,
            questionCutoffSeconds: cutoff,
            allowDecimal: false,
            allowNegative: false,
            autoAdvance: true,
            provideProblem: { last in
                let context = AdditionContext(
                    lastProblem: last,
                    lastSubtype: last?.subtype.flatMap { AdditionSubtype(rawValue: $0) }
                )
                return AdditionGenerator.generate(setup, context: context)
            }
        )
        return DrillViewModel(config: config)
    }
}
