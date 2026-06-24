//
//  SubtractionPractice.swift
//  math
//
//  Faithful port of `lib/subtractionPractice.ts` — four subtraction subtypes,
//  the borrow-bias on 2-digit−1-digit, and mixed blending.
//

import Foundation

// MARK: - Subtype & Mode

/// Mirrors `SubtractionSubtype`.
enum SubtractionSubtype: String, CaseIterable, Codable, Hashable, Identifiable {
    case facts
    case bridge10 = "bridge-10"
    case twoMinusOne = "two-digit-minus-one-digit"
    case twoMinusTwo = "two-digit-minus-two-digit"

    var id: String { rawValue }

    /// Mirrors `SUBTRACTION_SUBTYPE_LABELS`.
    var label: String {
        switch self {
        case .facts: return "Subtraction Facts"
        case .bridge10: return "Bridge Through 10"
        case .twoMinusOne: return "2-digit − 1-digit"
        case .twoMinusTwo: return "2-digit − 2-digit"
        }
    }
}

/// Mirrors `SubtractionMode`.
enum SubtractionMode: String, CaseIterable, Hashable, Identifiable {
    case facts
    case bridge10 = "bridge-10"
    case twoMinusOne = "two-digit-minus-one-digit"
    case twoMinusTwo = "two-digit-minus-two-digit"
    case mixed

    var id: String { rawValue }

    /// Mirrors `SUBTRACTION_MODE_LABELS`.
    var label: String {
        switch self {
        case .facts: return "Subtraction Facts"
        case .bridge10: return "Bridge Through 10"
        case .twoMinusOne: return "2-digit − 1-digit"
        case .twoMinusTwo: return "2-digit − 2-digit"
        case .mixed: return "Mixed Fundamentals"
        }
    }

    var subtype: SubtractionSubtype? { SubtractionSubtype(rawValue: rawValue) }
}

// MARK: - Config & Context

struct SubtractionSetupConfig: Hashable {
    var mode: SubtractionMode = .facts
    var durationSeconds: Int = 60
    var cutoffEnabled: Bool = true
    var cutoffSeconds: Double = 2
}

struct SubtractionContext {
    var lastProblem: GeneratedProblem? = nil
    var lastSubtype: SubtractionSubtype? = nil
}

// MARK: - Generator

enum SubtractionGenerator {

    /// Mirrors `MIXED_SUBTRACTION_SUBTYPES`.
    static let mixedSubtypes: [SubtractionSubtype] = [.facts, .bridge10, .twoMinusOne, .twoMinusTwo]

    /// Mirrors `TWO_DIGIT_MINUS_ONE_DIGIT_BORROW_BIAS`.
    private static let borrowBias = 0.65

    private static func randomInt(_ min: Int, _ max: Int) -> Int {
        guard max >= min else { return min }
        return Int.random(in: min...max)
    }

    /// Mirrors `buildProblem` (uses the − minus glyph in the prompt).
    private static func buildProblem(_ a: Int, _ b: Int, _ subtype: SubtractionSubtype) -> GeneratedProblem {
        GeneratedProblem(
            prompt: "\(a) − \(b)",
            answer: Double(a - b),
            a: Double(a),
            b: Double(b),
            origin: .sub,
            key: "\(a)-\(b)",
            subtype: subtype.rawValue
        )
    }

    /// Mirrors `pickNonRepeating`.
    private static func pickNonRepeating(_ build: () -> GeneratedProblem, _ last: GeneratedProblem?) -> GeneratedProblem {
        var candidate = build()
        var attempts = 0
        while let last, candidate.key == last.key, candidate.subtype == last.subtype, attempts < 20 {
            candidate = build()
            attempts += 1
        }
        return candidate
    }

    private static func generateFacts(_ last: GeneratedProblem?) -> GeneratedProblem {
        pickNonRepeating({
            let a = randomInt(0, 9)
            let b = randomInt(0, a)
            return buildProblem(a, b, .facts)
        }, last)
    }

    private static func generateBridge10(_ last: GeneratedProblem?) -> GeneratedProblem {
        pickNonRepeating({
            let a = randomInt(11, 18)
            let ones = a % 10
            let minB = ones + 1
            let b = randomInt(minB, 9)
            return buildProblem(a, b, .bridge10)
        }, last)
    }

    /// Mirrors `generateTwoDigitMinusOneDigitProblem` including the borrow bias.
    private static func generateTwoMinusOne(_ last: GeneratedProblem?) -> GeneratedProblem {
        pickNonRepeating({
            var a = randomInt(10, 99)
            var b = randomInt(1, 9)

            if Double.random(in: 0..<1) < borrowBias {
                var attempts = 0
                while a % 10 >= b && attempts < 12 {
                    a = randomInt(10, 99)
                    b = randomInt(1, 9)
                    attempts += 1
                }
            }

            if a < b { swap(&a, &b) }
            return buildProblem(a, b, .twoMinusOne)
        }, last)
    }

    private static func generateTwoMinusTwo(_ last: GeneratedProblem?) -> GeneratedProblem {
        pickNonRepeating({
            var a = randomInt(10, 99)
            var b = randomInt(10, 99)
            if a < b { swap(&a, &b) }
            return buildProblem(a, b, .twoMinusTwo)
        }, last)
    }

    /// Mirrors `generateProblemForSubtype`.
    private static func generate(for subtype: SubtractionSubtype, _ last: GeneratedProblem?) -> GeneratedProblem {
        switch subtype {
        case .facts: return generateFacts(last)
        case .bridge10: return generateBridge10(last)
        case .twoMinusOne: return generateTwoMinusOne(last)
        case .twoMinusTwo: return generateTwoMinusTwo(last)
        }
    }

    /// Mirrors `pickMixedSubtype`.
    private static func pickMixedSubtype(_ enabled: [SubtractionSubtype], _ lastSubtype: SubtractionSubtype?) -> SubtractionSubtype {
        var subtype = enabled[randomInt(0, enabled.count - 1)]
        var attempts = 0
        while enabled.count > 1, let lastSubtype, subtype == lastSubtype, attempts < 6 {
            subtype = enabled[randomInt(0, enabled.count - 1)]
            attempts += 1
        }
        return subtype
    }

    /// Mirrors `generateSubtractionProblem`.
    static func generate(_ setup: SubtractionSetupConfig, context: SubtractionContext = SubtractionContext()) -> GeneratedProblem? {
        if setup.mode != .mixed, let subtype = setup.mode.subtype {
            return generate(for: subtype, context.lastProblem)
        }

        var subtype = pickMixedSubtype(mixedSubtypes, context.lastSubtype)
        var problem: GeneratedProblem? = generate(for: subtype, context.lastProblem)

        // Mirrors the (effectively no-op, since results are non-nil) retry loop.
        var attempts = 0
        while problem == nil && attempts < 6 {
            subtype = pickMixedSubtype(mixedSubtypes, context.lastSubtype)
            problem = generate(for: subtype, context.lastProblem)
            attempts += 1
        }
        return problem
    }
}
