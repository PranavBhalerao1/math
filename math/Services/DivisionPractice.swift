//
//  DivisionPractice.swift
//  math
//
//  Faithful port of `lib/divisionPractice.ts` — five division subtypes built
//  from precomputed candidate pools, plus percent practice and round-robin
//  mixed mode. Candidate pools are built once and cached (mirroring the
//  module-level constants in the source).
//

import Foundation

// MARK: - Mode & Subtype

/// Mirrors `DivisionMode`.
enum DivisionMode: String, CaseIterable, Hashable, Identifiable {
    case facts
    case twoDigit = "two-digit-div-by-one-digit"
    case threeDigit = "three-digit-div-by-one-digit"
    case missingValue = "missing-value"
    case percent
    case mixed

    var id: String { rawValue }

    /// Mirrors `DIVISION_MODE_LABELS`.
    var label: String {
        switch self {
        case .facts: return "Division Facts"
        case .twoDigit: return "2-digit / 1-digit"
        case .threeDigit: return "3-digit / 1-digit"
        case .missingValue: return "Missing Value"
        case .percent: return "Percent Practice"
        case .mixed: return "Mixed Speed Mode"
        }
    }

    /// The concrete subtype (non-mixed) this mode resolves to, if any.
    var subtype: DivisionSubtype? { DivisionSubtype(rawValue: rawValue) }
}

/// Mirrors `DivisionSubtype = Exclude<DivisionMode, "mixed">`.
enum DivisionSubtype: String, CaseIterable, Hashable {
    case facts
    case twoDigit = "two-digit-div-by-one-digit"
    case threeDigit = "three-digit-div-by-one-digit"
    case missingValue = "missing-value"
    case percent
}

// MARK: - Config & Context

struct DivisionSetupConfig: Hashable {
    var mode: DivisionMode = .facts
    var durationSeconds: Int = 60
    var cutoffEnabled: Bool = true
    var cutoffSeconds: Double = 2
}

struct DivisionContext {
    var lastProblem: GeneratedProblem? = nil
    var lastSubtype: DivisionSubtype? = nil
    /// When set, mixed mode walks subtypes round-robin instead of randomly.
    var mixedIndex: Int? = nil
}

// MARK: - Generator

enum DivisionGenerator {

    /// Mirrors `MIXED_DIVISION_SUBTYPES`.
    static let mixedSubtypes: [DivisionSubtype] = [.facts, .twoDigit, .threeDigit, .missingValue, .percent]

    /// Mirrors `FRIENDLY_PERCENTS`.
    private static let friendlyPercents = [10, 20, 25, 50, 75]

    private struct PercentCandidate {
        let percent: Int
        let base: Int
        let answer: Double
    }

    // MARK: Random helpers

    private static func randomInt(_ min: Int, _ max: Int) -> Int {
        guard max >= min else { return min }
        return Int.random(in: min...max)
    }

    private static func pickOne<T>(_ items: [T]) -> T {
        items[randomInt(0, items.count - 1)]
    }

    /// Mirrors `pickWithNoImmediateRepeat`.
    private static func pickNoRepeat<T>(
        _ items: [T],
        getKey: (T) -> String,
        lastKey: String?,
        maxAttempts: Int = 20
    ) -> T {
        var picked = pickOne(items)
        var attempts = 0
        while let lastKey, getKey(picked) == lastKey, attempts < maxAttempts {
            picked = pickOne(items)
            attempts += 1
        }
        return picked
    }

    // MARK: Candidate pools (built once)

    private static func makeProblem(_ prompt: String, _ answer: Double, _ key: String, _ subtype: DivisionSubtype) -> GeneratedProblem {
        GeneratedProblem(prompt: prompt, answer: answer, origin: .div, key: key, subtype: subtype.rawValue)
    }

    private static let factsCandidates: [GeneratedProblem] = {
        var problems: [GeneratedProblem] = []
        for divisor in 2...12 {
            for quotient in 1...12 {
                let dividend = divisor * quotient
                problems.append(makeProblem("\(dividend) / \(divisor)", Double(quotient), "\(dividend)/\(divisor)", .facts))
            }
        }
        return problems
    }()

    private static let twoDigitCandidates: [GeneratedProblem] = {
        var problems: [GeneratedProblem] = []
        for divisor in 2...9 {
            for quotient in 2...40 {
                let dividend = divisor * quotient
                if dividend < 10 || dividend > 99 { continue }
                problems.append(makeProblem("\(dividend) / \(divisor)", Double(quotient), "\(dividend)/\(divisor)", .twoDigit))
            }
        }
        return problems
    }()

    private static let threeDigitCandidates: [GeneratedProblem] = {
        var problems: [GeneratedProblem] = []
        for divisor in 2...9 {
            for quotient in 12...120 {
                let dividend = divisor * quotient
                if dividend < 100 || dividend > 999 { continue }
                let ones = dividend % 10
                if ones == 1 || ones == 3 || ones == 7 || ones == 9 { continue }
                problems.append(makeProblem("\(dividend) / \(divisor)", Double(quotient), "\(dividend)/\(divisor)", .threeDigit))
            }
        }
        return problems
    }()

    private static let missingValueCandidates: [GeneratedProblem] = {
        var problems: [GeneratedProblem] = []
        for divisor in 2...12 {
            for quotient in 2...15 {
                let dividend = divisor * quotient
                problems.append(makeProblem("\(dividend) / x = \(quotient)", Double(divisor), "\(dividend)/x=\(quotient)", .missingValue))
                problems.append(makeProblem("x / \(divisor) = \(quotient)", Double(dividend), "x/\(divisor)=\(quotient)", .missingValue))
                problems.append(makeProblem("\(divisor) * x = \(dividend)", Double(quotient), "\(divisor)*x=\(dividend)", .missingValue))
                problems.append(makeProblem("\(dividend) = x * \(divisor)", Double(quotient), "\(dividend)=x*\(divisor)", .missingValue))
            }
        }
        return problems
    }()

    private static let percentCandidates: [PercentCandidate] = {
        var candidates: [PercentCandidate] = []
        for base in 20...200 {
            for percent in friendlyPercents {
                let product = base * percent
                if product % 100 != 0 { continue }
                candidates.append(PercentCandidate(percent: percent, base: base, answer: Double(product) / 100.0))
            }
        }
        return candidates
    }()

    // MARK: Generation

    /// Mirrors `generatePercentProblem`.
    private static func generatePercent(_ last: GeneratedProblem?) -> GeneratedProblem {
        let lastKey = (last?.subtype == DivisionSubtype.percent.rawValue) ? last?.key : nil
        let picked = pickNoRepeat(percentCandidates,
                                  getKey: { "\($0.percent)%of\($0.base)" },
                                  lastKey: lastKey)
        return makeProblem("\(picked.percent)% of \(picked.base)", picked.answer, "\(picked.percent)%of\(picked.base)", .percent)
    }

    /// Mirrors `generateFromPool`.
    private static func generateFromPool(_ subtype: DivisionSubtype, _ pool: [GeneratedProblem], _ last: GeneratedProblem?) -> GeneratedProblem {
        let lastKey = (last?.subtype == subtype.rawValue) ? last?.key : nil
        return pickNoRepeat(pool, getKey: { $0.key }, lastKey: lastKey)
    }

    /// Mirrors `generateForSubtype`.
    private static func generate(for subtype: DivisionSubtype, _ context: DivisionContext) -> GeneratedProblem {
        switch subtype {
        case .facts: return generateFromPool(.facts, factsCandidates, context.lastProblem)
        case .twoDigit: return generateFromPool(.twoDigit, twoDigitCandidates, context.lastProblem)
        case .threeDigit: return generateFromPool(.threeDigit, threeDigitCandidates, context.lastProblem)
        case .missingValue: return generateFromPool(.missingValue, missingValueCandidates, context.lastProblem)
        case .percent: return generatePercent(context.lastProblem)
        }
    }

    /// Mirrors `pickMixedSubtype`.
    private static func pickMixedSubtype(_ context: DivisionContext) -> DivisionSubtype {
        if let mixedIndex = context.mixedIndex {
            let safeIndex = max(0, mixedIndex)
            return mixedSubtypes[safeIndex % mixedSubtypes.count]
        }

        let picked = pickOne(mixedSubtypes)
        if mixedSubtypes.count < 2 || context.lastSubtype != picked {
            return picked
        }
        let fallbackPool = mixedSubtypes.filter { $0 != context.lastSubtype }
        return pickOne(fallbackPool)
    }

    /// Mirrors `generateDivisionProblem`.
    static func generate(_ setup: DivisionSetupConfig, context: DivisionContext = DivisionContext()) -> GeneratedProblem {
        let subtype: DivisionSubtype
        if setup.mode == .mixed {
            subtype = pickMixedSubtype(context)
        } else {
            subtype = setup.mode.subtype ?? .facts
        }
        return generate(for: subtype, context)
    }
}
