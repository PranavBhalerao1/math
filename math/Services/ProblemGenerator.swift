//
//  ProblemGenerator.swift
//  math
//
//  Faithful port of `lib/problemGenerator.ts`. Produces the basic
//  add/sub/mult/div problems used by milestone drills and the mixed drill.
//

import Foundation

// MARK: - Mixed Problem Config

/// Per-operation `[aRange, bRange]` overrides for the mixed drill.
/// Mirrors `MixedProblemConfig`.
struct MixedProblemConfig {
    var ranges: [DrillOp: (a: ClosedRange<Int>, b: ClosedRange<Int>)]

    init(ranges: [DrillOp: (a: ClosedRange<Int>, b: ClosedRange<Int>)] = [:]) {
        self.ranges = ranges
    }
}

// MARK: - Problem Generator

enum ProblemGenerator {

    /// Mirrors the module-level `COMPLEMENT_PAIRS`.
    private static let complementPairs: [(Int, Int)] = [
        (1, 9), (2, 8), (3, 7), (4, 6), (5, 5),
        (6, 4), (7, 3), (8, 2), (9, 1)
    ]

    // MARK: Random helpers

    /// Mirrors `randomInt(min, max)` (inclusive).
    static func randomInt(_ min: Int, _ max: Int) -> Int {
        guard max >= min else { return min }
        return Int.random(in: min...max)
    }

    private static func pick(in range: ClosedRange<Int>) -> Int {
        randomInt(range.lowerBound, range.upperBound)
    }

    // MARK: Builders

    /// Mirrors `buildAdditionProblem`.
    static func buildAddition(_ aRange: ClosedRange<Int>, _ bRange: ClosedRange<Int>) -> GeneratedProblem {
        let a = pick(in: aRange)
        let b = pick(in: bRange)
        return GeneratedProblem(prompt: "\(a) + \(b)", answer: Double(a + b),
                                a: Double(a), b: Double(b), origin: .add)
    }

    /// Mirrors `buildSubtractionProblem` (swaps so the result is non-negative).
    static func buildSubtraction(_ aRange: ClosedRange<Int>, _ bRange: ClosedRange<Int>) -> GeneratedProblem {
        let rawA = pick(in: aRange)
        let rawB = pick(in: bRange)
        let a = max(rawA, rawB)
        let b = min(rawA, rawB)
        return GeneratedProblem(prompt: "\(a) - \(b)", answer: Double(a - b),
                                a: Double(a), b: Double(b), origin: .sub)
    }

    /// Mirrors `buildMultiplicationProblem`.
    static func buildMultiplication(_ aRange: ClosedRange<Int>, _ bRange: ClosedRange<Int>) -> GeneratedProblem {
        let a = pick(in: aRange)
        let b = pick(in: bRange)
        return GeneratedProblem(prompt: "\(a) x \(b)", answer: Double(a * b),
                                a: Double(a), b: Double(b), origin: .mult)
    }

    /// Mirrors `buildDivisionProblem`, including the D5 three-digit retry loop.
    static func buildDivision(
        _ aRange: ClosedRange<Int>,
        _ bRange: ClosedRange<Int>,
        milestoneId: String? = nil
    ) -> GeneratedProblem {
        var answer = pick(in: aRange)
        var divisor = pick(in: bRange)
        var dividend = answer * divisor

        if milestoneId == "D5" {
            var attempts = 0
            while (dividend < 100 || dividend > 999) && attempts < 2000 {
                answer = pick(in: aRange)
                divisor = pick(in: bRange)
                dividend = answer * divisor
                attempts += 1
            }
        }

        return GeneratedProblem(prompt: "\(dividend) / \(divisor)", answer: Double(answer),
                                a: Double(dividend), b: Double(divisor), origin: .div)
    }

    // MARK: Public API

    /// Mirrors `generateMixedProblem`.
    static func generateMixed(ops: [DrillOp], config: MixedProblemConfig? = nil) -> GeneratedProblem {
        precondition(!ops.isEmpty, "generateMixedProblem requires at least one operation")

        let op = ops[randomInt(0, ops.count - 1)]

        let defaults: [DrillOp: (a: ClosedRange<Int>, b: ClosedRange<Int>)] = [
            .add: (10...99, 10...99),
            .sub: (10...99, 10...99),
            .mult: (2...12, 2...12),
            .div: (2...12, 2...12)
        ]

        // Force-unwrap avoided: defaults always contains every DrillOp case.
        let fallback = defaults[op] ?? (1...10, 1...10)
        let selected = config?.ranges[op] ?? fallback

        switch op {
        case .add: return buildAddition(selected.a, selected.b)
        case .sub: return buildSubtraction(selected.a, selected.b)
        case .mult: return buildMultiplication(selected.a, selected.b)
        case .div: return buildDivision(selected.a, selected.b)
        }
    }

    /// Mirrors `generateProblem(milestone)`.
    static func generate(for milestone: DrillMilestone) -> GeneratedProblem {
        if milestone.specialMode == .complements {
            let pair = complementPairs[randomInt(0, complementPairs.count - 1)]
            return GeneratedProblem(prompt: "\(pair.0) + ?", answer: Double(pair.1),
                                    a: Double(pair.0), b: Double(pair.1), origin: .complements)
        }

        switch milestone.op {
        case .add: return buildAddition(milestone.aRange, milestone.bRange)
        case .sub: return buildSubtraction(milestone.aRange, milestone.bRange)
        case .mult: return buildMultiplication(milestone.aRange, milestone.bRange)
        case .div: return buildDivision(milestone.aRange, milestone.bRange, milestoneId: milestone.id)
        }
    }
}
