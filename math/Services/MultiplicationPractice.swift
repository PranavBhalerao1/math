//
//  MultiplicationPractice.swift
//  math
//
//  Faithful port of the `createProblem` logic in
//  `MultiplicationPracticePageClient.tsx`. The multiplication practice screen
//  selects any subset of times-tables (1–20) and a multiplier range, then
//  draws random `table × multiplier` facts with no immediate repeat.
//

import Foundation

// MARK: - Config & Context

struct MultiplicationSetupConfig: Hashable {
    /// Selected tables (1...20). Empty means "no problems available".
    var selectedTables: [Int] = []
    var multMin: Int = 1
    var multMax: Int = 20
    var durationSeconds: Int = 60
    var cutoffEnabled: Bool = true
    var cutoffSeconds: Double = 2
}

struct MultiplicationContext {
    var lastProblem: GeneratedProblem? = nil
    var lastTable: Int? = nil
    var lastMultiplier: Int? = nil
}

// MARK: - Generator

enum MultiplicationGenerator {

    /// The 20 selectable tables, mirroring `TABLES` in the source.
    static let tables: [Int] = Array(1...20)

    private static func randomInt(_ min: Int, _ max: Int) -> Int {
        guard max >= min else { return min }
        return Int.random(in: min...max)
    }

    /// Mirrors `createProblem(tables, minMult, maxMult, last)`.
    static func generate(_ setup: MultiplicationSetupConfig, context: MultiplicationContext = MultiplicationContext()) -> GeneratedProblem? {
        let tables = setup.selectedTables
        guard !tables.isEmpty else { return nil }

        let minMult = setup.multMin
        let maxMult = max(setup.multMax, setup.multMin)

        var table = tables[randomInt(0, tables.count - 1)]
        var multiplier = randomInt(minMult, maxMult)
        var attempts = 0

        while let lastTable = context.lastTable,
              let lastMultiplier = context.lastMultiplier,
              table == lastTable, multiplier == lastMultiplier, attempts < 20 {
            table = tables[randomInt(0, tables.count - 1)]
            multiplier = randomInt(minMult, maxMult)
            attempts += 1
        }

        return GeneratedProblem(
            prompt: "\(table) × \(multiplier)",
            answer: Double(table * multiplier),
            a: Double(table),
            b: Double(multiplier),
            origin: .mult,
            key: "\(table)x\(multiplier)"
        )
    }
}
