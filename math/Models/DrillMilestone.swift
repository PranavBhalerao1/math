//
//  DrillMilestone.swift
//  math
//
//  The range-bearing milestone consumed by `ProblemGenerator`. Mirrors the
//  `Milestone` type in `types/index.ts` (distinct from the catalogue
//  `Milestone` in `lib/milestones.ts`, modelled separately as `Milestone`).
//

import Foundation

// MARK: - Special Mode

/// Special generation modes a drill milestone can request.
/// Mirrors `Milestone["specialMode"]` in `types/index.ts`.
enum SpecialMode: String, Codable, Hashable {
    case timesTable = "times-table"
    case complements
}

// MARK: - Drill Milestone

/// Operation + numeric range configuration used by `ProblemGenerator`.
struct DrillMilestone: Hashable {
    var id: String
    var op: DrillOp
    var label: String
    /// Inclusive `[min, max]` range for the first operand.
    var aRange: ClosedRange<Int>
    /// Inclusive `[min, max]` range for the second operand.
    var bRange: ClosedRange<Int>
    var threshold: Int = 0
    var strategyNote: String? = nil
    var specialMode: SpecialMode? = nil

    init(
        id: String,
        op: DrillOp,
        label: String,
        aRange: ClosedRange<Int>,
        bRange: ClosedRange<Int>,
        threshold: Int = 0,
        strategyNote: String? = nil,
        specialMode: SpecialMode? = nil
    ) {
        self.id = id
        self.op = op
        self.label = label
        self.aRange = aRange
        self.bRange = bRange
        self.threshold = threshold
        self.strategyNote = strategyNote
        self.specialMode = specialMode
    }
}
