//
//  MultiplicationPracticeViewModel.swift
//  math
//
//  Setup + session orchestration for the multiplication practice screen.
//  Mirrors `MultiplicationPracticePageClient.tsx`: pick any subset of tables
//  (1–20) and a multiplier range. No-repeat uses the previous table/multiplier
//  derived from the last problem's operands.
//

import Foundation
import Observation

// MARK: - Multiplication Practice View Model

@Observable
@MainActor
final class MultiplicationPracticeViewModel {

    // MARK: Config

    var selectedTables: Set<Int> = []
    var multMin = 1
    var multMax = 20
    var cutoffEnabled = true
    var cutoffSeconds: Double = 2
    var durationChoice: DurationChoice = .preset(60)
    var customDuration = 60

    let cutoffPresets: [Double] = [1.5, 2, 3, 5]
    let durationPresets: [Int] = [60, 120, 180]
    let allTables = MultiplicationGenerator.tables

    // MARK: Derived

    var effectiveDuration: Int {
        switch durationChoice {
        case let .preset(seconds): return seconds
        case .custom: return max(10, customDuration)
        }
    }

    var sortedTables: [Int] { selectedTables.sorted() }

    /// Total unique facts available given the selection. Mirrors `totalFacts`.
    var totalFacts: Int {
        let span = max(multMax, multMin) - multMin + 1
        return sortedTables.count * span
    }

    var canStart: Bool { !selectedTables.isEmpty }

    func toggleTable(_ table: Int) {
        if selectedTables.contains(table) {
            selectedTables.remove(table)
        } else {
            selectedTables.insert(table)
        }
    }

    var setup: MultiplicationSetupConfig {
        MultiplicationSetupConfig(selectedTables: sortedTables, multMin: multMin,
                                  multMax: max(multMax, multMin),
                                  durationSeconds: effectiveDuration,
                                  cutoffEnabled: cutoffEnabled, cutoffSeconds: cutoffSeconds)
    }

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
                let context = MultiplicationContext(
                    lastProblem: last,
                    lastTable: last.map { Int($0.a) },
                    lastMultiplier: last.map { Int($0.b) }
                )
                return MultiplicationGenerator.generate(setup, context: context)
            }
        )
        return DrillViewModel(config: config)
    }
}
