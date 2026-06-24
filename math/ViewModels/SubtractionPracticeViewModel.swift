//
//  SubtractionPracticeViewModel.swift
//  math
//
//  Setup + session orchestration for the subtraction practice screen. The web
//  subtraction client exposes mode + cutoff + duration (no numeric range
//  config), so this view model mirrors that surface.
//

import Foundation
import Observation

// MARK: - Subtraction Practice View Model

@Observable
@MainActor
final class SubtractionPracticeViewModel {

    // MARK: Config

    var mode: SubtractionMode = .facts
    var cutoffEnabled = true
    var cutoffSeconds: Double = 2
    var durationChoice: DurationChoice = .preset(60)
    var customDuration = 60

    let cutoffPresets: [Double] = [1.5, 2, 3, 5]
    let durationPresets: [Int] = [60, 120, 180]

    // MARK: Derived

    var effectiveDuration: Int {
        switch durationChoice {
        case let .preset(seconds): return seconds
        case .custom: return max(10, customDuration)
        }
    }

    var setup: SubtractionSetupConfig {
        SubtractionSetupConfig(mode: mode, durationSeconds: effectiveDuration,
                               cutoffEnabled: cutoffEnabled, cutoffSeconds: cutoffSeconds)
    }

    var canStart: Bool { true }

    // MARK: Drill construction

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
                let context = SubtractionContext(
                    lastProblem: last,
                    lastSubtype: last?.subtype.flatMap { SubtractionSubtype(rawValue: $0) }
                )
                return SubtractionGenerator.generate(setup, context: context)
            }
        )
        return DrillViewModel(config: config)
    }
}
