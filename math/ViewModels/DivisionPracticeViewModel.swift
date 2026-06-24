//
//  DivisionPracticeViewModel.swift
//  math
//
//  Setup + session orchestration for the division practice screen. Division
//  answers can be decimals (percent practice yields e.g. 7.5), so the numpad
//  enables the decimal point.
//

import Foundation
import Observation

// MARK: - Division Practice View Model

@Observable
@MainActor
final class DivisionPracticeViewModel {

    // MARK: Config

    var mode: DivisionMode = .facts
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

    var setup: DivisionSetupConfig {
        DivisionSetupConfig(mode: mode, durationSeconds: effectiveDuration,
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
            // Percent practice produces decimal answers (e.g. 7.5), so allow it.
            allowDecimal: true,
            allowNegative: false,
            autoAdvance: true,
            provideProblem: { last in
                let context = DivisionContext(
                    lastProblem: last,
                    lastSubtype: last?.subtype.flatMap { DivisionSubtype(rawValue: $0) }
                )
                return DivisionGenerator.generate(setup, context: context)
            }
        )
        return DrillViewModel(config: config)
    }
}
