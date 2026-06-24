//
//  AdditionPractice.swift
//  math
//
//  Faithful port of `lib/additionPractice.ts` — the six addition subtypes,
//  their config, the no-immediate-repeat pickers, mixed blending, and pool
//  estimation used by the addition practice setup preview.
//

import Foundation

// MARK: - Subtype & Mode

/// Mirrors `AdditionSubtype`.
enum AdditionSubtype: String, CaseIterable, Codable, Hashable, Identifiable {
    case facts
    case make10 = "make-10"
    case near10 = "near-10"
    case oneDigitPlusTwoDigit = "one-digit-plus-two-digit"
    case twoDigitPlusTwoDigit = "two-digit-plus-two-digit"

    var id: String { rawValue }

    /// Mirrors `ADDITION_SUBTYPE_LABELS`.
    var label: String {
        switch self {
        case .facts: return "Addition Facts"
        case .make10: return "Make 10"
        case .near10: return "Near 10"
        case .oneDigitPlusTwoDigit: return "1-digit + 2-digit"
        case .twoDigitPlusTwoDigit: return "2-digit + 2-digit"
        }
    }
}

/// Mirrors `AdditionMode` (subtypes plus `mixed`).
enum AdditionMode: String, CaseIterable, Hashable, Identifiable {
    case facts
    case make10 = "make-10"
    case near10 = "near-10"
    case oneDigitPlusTwoDigit = "one-digit-plus-two-digit"
    case twoDigitPlusTwoDigit = "two-digit-plus-two-digit"
    case mixed

    var id: String { rawValue }

    /// Mirrors `ADDITION_MODE_LABELS`.
    var label: String {
        switch self {
        case .facts: return "Addition Facts"
        case .make10: return "Make 10"
        case .near10: return "Near 10"
        case .oneDigitPlusTwoDigit: return "1-digit + 2-digit"
        case .twoDigitPlusTwoDigit: return "2-digit + 2-digit"
        case .mixed: return "Mixed Addition"
        }
    }

    var subtype: AdditionSubtype? { AdditionSubtype(rawValue: rawValue) }
}

// MARK: - Config

struct AdditionFactsConfig: Hashable {
    var minAddend: Int = 2
    var maxAddend: Int = 9
    var excludeZeroOne: Bool = false
    var excludeDoubles: Bool = false
}

struct OneDigitPlusTwoDigitConfig: Hashable {
    var oneDigitMin: Int = 2
    var oneDigitMax: Int = 9
    var twoDigitMin: Int = 10
    var twoDigitMax: Int = 99
}

struct TwoDigitPlusTwoDigitConfig: Hashable {
    var minAddend: Int = 10
    var maxAddend: Int = 99
    var favorCarrying: Bool = false
}

struct MixedAdditionConfig: Hashable {
    var enabledSubtypes: [AdditionSubtype] = AdditionGenerator.mixedSubtypes
}

/// Mirrors `AdditionSetupConfig`.
struct AdditionSetupConfig: Hashable {
    var mode: AdditionMode = .facts
    var durationSeconds: Int = 60
    var cutoffEnabled: Bool = true
    var cutoffSeconds: Double = 2
    var facts = AdditionFactsConfig()
    var oneDigitPlusTwoDigit = OneDigitPlusTwoDigitConfig()
    var twoDigitPlusTwoDigit = TwoDigitPlusTwoDigitConfig()
    var mixed = MixedAdditionConfig()
}

/// Generation context tracking the last problem to avoid immediate repeats.
/// Mirrors `AdditionGeneratorContext`.
struct AdditionContext {
    var lastProblem: GeneratedProblem? = nil
    var lastSubtype: AdditionSubtype? = nil
}

// MARK: - Generator

enum AdditionGenerator {

    /// Mirrors `MIXED_ADDITION_SUBTYPES`.
    static let mixedSubtypes: [AdditionSubtype] = [
        .facts, .make10, .near10, .oneDigitPlusTwoDigit, .twoDigitPlusTwoDigit
    ]

    /// Mirrors `MAKE_10_PAIRS`.
    private static let make10Pairs: [(Int, Int)] = [(9, 1), (8, 2), (7, 3), (6, 4), (5, 5)]

    /// Mirrors `NEAR_10_PAIRS`.
    private static let near10Pairs: [(Int, Int)] = [
        (9, 2), (9, 3), (9, 4), (9, 5), (9, 6), (9, 7), (9, 8), (9, 9),
        (8, 2), (8, 3), (8, 4), (8, 5), (8, 6), (8, 7), (8, 8), (8, 9)
    ]

    // MARK: Low-level helpers

    private static func randomInt(_ min: Int, _ max: Int) -> Int {
        guard max >= min else { return min }
        return Int.random(in: min...max)
    }

    private static func clamp(_ value: Int, _ min: Int, _ max: Int) -> Int {
        Swift.min(max, Swift.max(min, value))
    }

    /// Mirrors `normalizeRange` (floors then clamps then orders).
    private static func normalizeRange(_ minV: Int, _ maxV: Int, _ floor: Int, _ ceiling: Int) -> (Int, Int) {
        let safeMin = clamp(minV, floor, ceiling)
        let safeMax = clamp(maxV, floor, ceiling)
        return safeMin <= safeMax ? (safeMin, safeMax) : (safeMax, safeMin)
    }

    private static func countInRange(_ minV: Int, _ maxV: Int) -> Int {
        maxV < minV ? 0 : maxV - minV + 1
    }

    /// Mirrors `buildProblem` — note the `carries` flag and `sumFamily`.
    private static func buildProblem(_ a: Int, _ b: Int, _ subtype: AdditionSubtype) -> GeneratedProblem {
        let answer = a + b
        return GeneratedProblem(
            prompt: "\(a) + \(b)",
            answer: Double(answer),
            a: Double(a),
            b: Double(b),
            origin: .addition,
            key: "\(a)+\(b)",
            subtype: subtype.rawValue,
            sumFamily: answer,
            carries: (a % 10) + (b % 10) >= 10
        )
    }

    // MARK: Config normalization

    private static func normalizeFacts(_ config: AdditionFactsConfig) -> AdditionFactsConfig {
        let (lo, hi) = normalizeRange(config.minAddend, config.maxAddend, 0, 20)
        return AdditionFactsConfig(minAddend: lo, maxAddend: hi,
                                   excludeZeroOne: config.excludeZeroOne,
                                   excludeDoubles: config.excludeDoubles)
    }

    private static func normalizeOnePlusTwo(_ config: OneDigitPlusTwoDigitConfig) -> OneDigitPlusTwoDigitConfig {
        let (oneMin, oneMax) = normalizeRange(config.oneDigitMin, config.oneDigitMax, 1, 9)
        let (twoMin, twoMax) = normalizeRange(config.twoDigitMin, config.twoDigitMax, 10, 99)
        return OneDigitPlusTwoDigitConfig(oneDigitMin: oneMin, oneDigitMax: oneMax,
                                          twoDigitMin: twoMin, twoDigitMax: twoMax)
    }

    private static func normalizeTwoPlusTwo(_ config: TwoDigitPlusTwoDigitConfig) -> TwoDigitPlusTwoDigitConfig {
        let (lo, hi) = normalizeRange(config.minAddend, config.maxAddend, 10, 99)
        return TwoDigitPlusTwoDigitConfig(minAddend: lo, maxAddend: hi, favorCarrying: config.favorCarrying)
    }

    /// Mirrors `buildFactsPairs`.
    private static func buildFactsPairs(_ config: AdditionFactsConfig) -> [(Int, Int)] {
        let normalized = normalizeFacts(config)
        var pairs: [(Int, Int)] = []
        var a = normalized.minAddend
        while a <= normalized.maxAddend {
            var b = normalized.minAddend
            while b <= a {
                let skipZeroOne = normalized.excludeZeroOne && (a <= 1 || b <= 1)
                let skipDoubles = normalized.excludeDoubles && a == b
                if !skipZeroOne && !skipDoubles {
                    pairs.append((a, b))
                }
                b += 1
            }
            a += 1
        }
        return pairs
    }

    // MARK: Pickers

    /// Mirrors `pickPairWithoutImmediateRepeat`.
    private static func pickPairNoRepeat(
        _ pairs: [(Int, Int)],
        _ subtype: AdditionSubtype,
        _ last: GeneratedProblem?
    ) -> GeneratedProblem? {
        guard !pairs.isEmpty else { return nil }

        var pair = pairs[randomInt(0, pairs.count - 1)]
        var candidate = buildProblem(pair.0, pair.1, subtype)
        var attempts = 0

        while let last, candidate.key == last.key, candidate.subtype == last.subtype, attempts < 20 {
            pair = pairs[randomInt(0, pairs.count - 1)]
            candidate = buildProblem(pair.0, pair.1, subtype)
            attempts += 1
        }
        return candidate
    }

    private static func generateFacts(_ setup: AdditionSetupConfig, _ last: GeneratedProblem?) -> GeneratedProblem? {
        pickPairNoRepeat(buildFactsPairs(setup.facts), .facts, last)
    }

    private static func generateMake10(_ last: GeneratedProblem?) -> GeneratedProblem? {
        pickPairNoRepeat(make10Pairs, .make10, last)
    }

    private static func generateNear10(_ last: GeneratedProblem?) -> GeneratedProblem? {
        pickPairNoRepeat(near10Pairs, .near10, last)
    }

    /// Mirrors `generateOneDigitPlusTwoDigitProblem`.
    private static func generateOnePlusTwo(_ setup: AdditionSetupConfig, _ last: GeneratedProblem?) -> GeneratedProblem? {
        let n = normalizeOnePlusTwo(setup.oneDigitPlusTwoDigit)
        let oneCount = countInRange(n.oneDigitMin, n.oneDigitMax)
        let twoCount = countInRange(n.twoDigitMin, n.twoDigitMax)
        guard oneCount != 0, twoCount != 0 else { return nil }

        var a = randomInt(n.oneDigitMin, n.oneDigitMax)
        var b = randomInt(n.twoDigitMin, n.twoDigitMax)
        var candidate = buildProblem(a, b, .oneDigitPlusTwoDigit)
        var attempts = 0

        while let last, candidate.key == last.key, candidate.subtype == last.subtype, attempts < 20 {
            a = randomInt(n.oneDigitMin, n.oneDigitMax)
            b = randomInt(n.twoDigitMin, n.twoDigitMax)
            candidate = buildProblem(a, b, .oneDigitPlusTwoDigit)
            attempts += 1
        }
        return candidate
    }

    /// Mirrors `generateTwoDigitPlusTwoDigitProblem` including the carry bias.
    private static func generateTwoPlusTwo(_ setup: AdditionSetupConfig, _ last: GeneratedProblem?) -> GeneratedProblem? {
        let n = normalizeTwoPlusTwo(setup.twoDigitPlusTwoDigit)
        guard countInRange(n.minAddend, n.maxAddend) != 0 else { return nil }

        var a = randomInt(n.minAddend, n.maxAddend)
        var b = randomInt(n.minAddend, n.maxAddend)

        if n.favorCarrying {
            var attempts = 0
            while (a % 10) + (b % 10) < 10 && attempts < 8 {
                a = randomInt(n.minAddend, n.maxAddend)
                b = randomInt(n.minAddend, n.maxAddend)
                attempts += 1
            }
        }

        if a < b { swap(&a, &b) }

        var candidate = buildProblem(a, b, .twoDigitPlusTwoDigit)
        var repeatAttempts = 0

        while let last, candidate.key == last.key, candidate.subtype == last.subtype, repeatAttempts < 20 {
            a = randomInt(n.minAddend, n.maxAddend)
            b = randomInt(n.minAddend, n.maxAddend)
            if n.favorCarrying && (a % 10) + (b % 10) < 10 {
                repeatAttempts += 1
                continue
            }
            if a < b { swap(&a, &b) }
            candidate = buildProblem(a, b, .twoDigitPlusTwoDigit)
            repeatAttempts += 1
        }
        return candidate
    }

    /// Mirrors `generateProblemForSubtype`.
    private static func generate(for subtype: AdditionSubtype, _ setup: AdditionSetupConfig, _ last: GeneratedProblem?) -> GeneratedProblem? {
        switch subtype {
        case .facts: return generateFacts(setup, last)
        case .make10: return generateMake10(last)
        case .near10: return generateNear10(last)
        case .oneDigitPlusTwoDigit: return generateOnePlusTwo(setup, last)
        case .twoDigitPlusTwoDigit: return generateTwoPlusTwo(setup, last)
        }
    }

    /// Mirrors `pickMixedSubtype`.
    private static func pickMixedSubtype(_ enabled: [AdditionSubtype], _ lastSubtype: AdditionSubtype?) -> AdditionSubtype? {
        guard !enabled.isEmpty else { return nil }
        var subtype = enabled[randomInt(0, enabled.count - 1)]
        var attempts = 0
        while enabled.count > 1, let lastSubtype, subtype == lastSubtype, attempts < 6 {
            subtype = enabled[randomInt(0, enabled.count - 1)]
            attempts += 1
        }
        return subtype
    }

    // MARK: Pool estimation

    private static func estimateSubtypePool(_ subtype: AdditionSubtype, _ setup: AdditionSetupConfig) -> Int {
        switch subtype {
        case .facts:
            return buildFactsPairs(setup.facts).count
        case .make10:
            return make10Pairs.count
        case .near10:
            return near10Pairs.count
        case .oneDigitPlusTwoDigit:
            let n = normalizeOnePlusTwo(setup.oneDigitPlusTwoDigit)
            return countInRange(n.oneDigitMin, n.oneDigitMax) * countInRange(n.twoDigitMin, n.twoDigitMax)
        case .twoDigitPlusTwoDigit:
            let n = normalizeTwoPlusTwo(setup.twoDigitPlusTwoDigit)
            let rangeCount = countInRange(n.minAddend, n.maxAddend)
            return Int((Double(rangeCount * (rangeCount + 1)) / 2).rounded())
        }
    }

    /// Mirrors `estimateAdditionPool`.
    static func estimatePool(_ setup: AdditionSetupConfig) -> Int {
        if setup.mode != .mixed, let subtype = setup.mode.subtype {
            return estimateSubtypePool(subtype, setup)
        }
        let enabled = setup.mixed.enabledSubtypes.filter { mixedSubtypes.contains($0) }
        guard !enabled.isEmpty else { return 0 }
        return enabled.reduce(0) { $0 + estimateSubtypePool($1, setup) }
    }

    // MARK: Public API

    /// Mirrors `generateAdditionProblem`.
    static func generate(_ setup: AdditionSetupConfig, context: AdditionContext = AdditionContext()) -> GeneratedProblem? {
        if setup.mode != .mixed, let subtype = setup.mode.subtype {
            return generate(for: subtype, setup, context.lastProblem)
        }

        let enabled = setup.mixed.enabledSubtypes.filter { mixedSubtypes.contains($0) }
        guard !enabled.isEmpty else { return nil }

        guard var subtype = pickMixedSubtype(enabled, context.lastSubtype) else { return nil }
        var problem = generate(for: subtype, setup, context.lastProblem)
        var attempts = 0

        while problem == nil && attempts < 6 {
            guard let next = pickMixedSubtype(enabled, context.lastSubtype) else { return nil }
            subtype = next
            problem = generate(for: subtype, setup, context.lastProblem)
            attempts += 1
        }
        return problem
    }
}
