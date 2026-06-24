//
//  GeneratedProblem.swift
//  math
//
//  The canonical "a problem to solve" value passed from generators into the
//  drill loop. Ported from `GeneratedProblem` in `lib/problemGenerator.ts`
//  and the `DrillSessionProblem` shape used by `DrillEngine.tsx`.
//

import Foundation

// MARK: - Problem Origin

/// Tags where a generated problem came from. Mirrors the `op` union in
/// `GeneratedProblem` (`Milestone["op"] | "complements"`).
enum ProblemOrigin: String, Codable, Hashable {
    case add
    case sub
    case mult
    case div
    case complements
    case addition
    case fraction
    case decimal
    case optiver
    case mixed
}

// MARK: - Generated Problem

/// A single arithmetic question with its numeric answer.
///
/// Every generator in the app ultimately produces one of these. The drill loop
/// only needs `prompt` (what to show) and `answer` (what to compare against),
/// matching `DrillSessionProblem` in `DrillEngine.tsx`; the remaining fields
/// carry classification metadata used by results breakdowns.
struct GeneratedProblem: Identifiable, Hashable {
    let id = UUID()

    /// The text shown to the user, e.g. `"23 + 45"`.
    let prompt: String

    /// The numeric answer used for the `abs(parsed - answer) < 0.0001` check.
    let answer: Double

    /// First operand / dividend (when meaningful).
    var a: Double = 0

    /// Second operand / divisor (when meaningful).
    var b: Double = 0

    /// Where this problem was generated from.
    var origin: ProblemOrigin = .mixed

    /// Stable de-duplication key used by the "no immediate repeat" pickers.
    var key: String = ""

    // MARK: Optional classification metadata (addition practice breakdowns)

    var subtype: String? = nil
    var sumFamily: Int? = nil
    var carries: Bool? = nil

    init(
        prompt: String,
        answer: Double,
        a: Double = 0,
        b: Double = 0,
        origin: ProblemOrigin = .mixed,
        key: String = "",
        subtype: String? = nil,
        sumFamily: Int? = nil,
        carries: Bool? = nil
    ) {
        self.prompt = prompt
        self.answer = answer
        self.a = a
        self.b = b
        self.origin = origin
        self.key = key.isEmpty ? prompt : key
        self.subtype = subtype
        self.sumFamily = sumFamily
        self.carries = carries
    }
}
