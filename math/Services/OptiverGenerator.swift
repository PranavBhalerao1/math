//
//  OptiverGenerator.swift
//  math
//
//  Faithful port of the test builder in `lib/optiverGenerator.ts`. Generates a
//  fixed 80-question multiple-choice set with a constrained category mix, a
//  scripted difficulty curve, plausibility-ranked distractors, and balanced
//  correct-answer positions. Relies on `SeededRNG` and `MathFormat` for
//  identical arithmetic to the web version.
//
//  NOTE: The web file also exports a legacy free-text `generateOptiverProblem`
//  used only by `DrillEngine`'s unused "optiver" mode. No route consumes it, so
//  it is intentionally not ported; the real Optiver experience is this builder.
//

import Foundation

// MARK: - Optiver Generator

enum OptiverGenerator {

    static let testSize = 80
    static let allowedDenominators = [2, 3, 4, 5, 6, 8, 10, 12, 16, 20, 25]

    // MARK: Template categories

    enum TemplateCategory: String, CaseIterable {
        case intAddSub = "int_add_sub"
        case intMulDiv = "int_mul_div"
        case decimalOps = "decimal_ops"
        case fractionOps = "fraction_ops"
        case conversionMissing = "conversion_missing"
    }

    /// Mirrors `TEMPLATE_CATEGORIES` ordering.
    static let templateCategories: [TemplateCategory] = [
        .intAddSub, .intMulDiv, .decimalOps, .fractionOps, .conversionMissing
    ]

    struct CategoryPlan {
        let weight: Double
        let target: Int
        let min: Int
        let max: Int
    }

    /// Mirrors `CATEGORY_PLAN`.
    static let categoryPlan: [TemplateCategory: CategoryPlan] = [
        .intAddSub: CategoryPlan(weight: 0.2, target: 16, min: 14, max: 18),
        .intMulDiv: CategoryPlan(weight: 0.25, target: 20, min: 18, max: 22),
        .decimalOps: CategoryPlan(weight: 0.2, target: 16, min: 14, max: 18),
        .fractionOps: CategoryPlan(weight: 0.2, target: 16, min: 14, max: 18),
        .conversionMissing: CategoryPlan(weight: 0.15, target: 12, min: 10, max: 14)
    ]

    private static func plan(_ category: TemplateCategory) -> CategoryPlan {
        categoryPlan[category] ?? CategoryPlan(weight: 0.2, target: 16, min: 14, max: 18)
    }

    // MARK: Draft & parsing

    struct DraftQuestion {
        let prompt: String
        let family: OptiverQuestionFamily
        let correctAnswer: String
        let distractorPool: [String]
    }

    private enum ParsedAnswer {
        case integer(Int)
        case decimalValue(Double)
        case fraction(Fraction)
    }

    private static func matches(_ text: String, _ pattern: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }

    /// Mirrors `parseAnswer`.
    private static func parseAnswer(_ answer: String) -> ParsedAnswer? {
        let trimmed = answer.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return nil }

        if matches(trimmed, "^-?\\d+$"), let value = Int(trimmed) {
            return .integer(value)
        }
        if matches(trimmed, "^-?\\d+\\.\\d+$"), let value = Double(trimmed) {
            return .decimalValue(value)
        }
        if matches(trimmed, "^-?\\d+/-?\\d+$") {
            let parts = trimmed.split(separator: "/", maxSplits: 1, omittingEmptySubsequences: false)
            guard parts.count == 2, let n = Int(parts[0]), let d = Int(parts[1]), d != 0 else { return nil }
            return .fraction(MathFormat.simplify(Fraction(n: n, d: d)))
        }
        if let parsed = Double(trimmed) {
            return .decimalValue(parsed)
        }
        return nil
    }

    /// Mirrors `toNumericValue`.
    private static func toNumericValue(_ answer: String) -> Double? {
        switch parseAnswer(answer) {
        case let .integer(value): return Double(value)
        case let .decimalValue(value): return value
        case let .fraction(value): return Double(value.n) / Double(value.d)
        case .none: return nil
        }
    }

    // MARK: Fallback & scoring

    /// Mirrors `makeGenericFallbackChoices`.
    private static func makeGenericFallbackChoices(_ correctAnswer: String) -> [String] {
        guard let parsed = parseAnswer(correctAnswer) else { return [] }

        switch parsed {
        case let .integer(value):
            let offsets = [1, 2, 3, 5, 10]
            var options: [String] = []
            for offset in offsets {
                options.append(String(value + offset))
                if value - offset >= 0 {
                    options.append(String(value - offset))
                }
            }
            return options

        case let .decimalValue(value):
            let offsets = [0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1.0]
            var options: [String] = []
            for offset in offsets {
                options.append(MathFormat.formatDecimal(value + offset, maxDecimals: 2, allowCanonicalEighths: true))
                let down = value - offset
                if down >= 0 {
                    options.append(MathFormat.formatDecimal(down, maxDecimals: 2, allowCanonicalEighths: true))
                }
            }
            return options

        case let .fraction(simplified):
            return [
                MathFormat.formatFraction(Fraction(n: simplified.n + 1, d: simplified.d)),
                MathFormat.formatFraction(Fraction(n: max(0, simplified.n - 1), d: simplified.d)),
                MathFormat.formatFraction(Fraction(n: simplified.n, d: simplified.d + 1)),
                MathFormat.formatFraction(Fraction(n: simplified.n, d: max(2, simplified.d - 1))),
                MathFormat.formatFractionRaw(simplified.n * 2, simplified.d * 2)
            ]
        }
    }

    /// Mirrors `scoreCandidate`.
    private static func scoreCandidate(_ candidate: String, _ correctAnswer: String) -> Double {
        if candidate == correctAnswer { return .infinity }

        let correctNumeric = toNumericValue(correctAnswer)
        let candidateNumeric = toNumericValue(candidate)
        guard let correctNumeric, let candidateNumeric else {
            return 50 + Double(abs(candidate.count - correctAnswer.count))
        }

        let delta = abs(candidateNumeric - correctNumeric)
        if delta < 1e-12 { return .infinity }
        let rel = delta / max(1, abs(correctNumeric))
        let signPenalty: Double = (sign(candidateNumeric) != sign(correctNumeric) && correctNumeric != 0) ? 2 : 0
        let magnitudePenalty: Double = (abs(candidateNumeric) > abs(correctNumeric) * 15 + 20) ? 4 : 0
        return rel + signPenalty + magnitudePenalty
    }

    /// JS `Math.sign` semantics.
    private static func sign(_ value: Double) -> Double {
        if value > 0 { return 1 }
        if value < 0 { return -1 }
        return 0
    }

    /// Mirrors `selectDistractors`.
    private static func selectDistractors(_ correctAnswer: String, _ candidates: [String], _ rng: SeededRNG) -> [String] {
        // [...new Set([...candidates, ...fallback])].filter(!= correct)
        var seen = Set<String>()
        var deduped: [String] = []
        for candidate in candidates + makeGenericFallbackChoices(correctAnswer) {
            if candidate == correctAnswer { continue }
            if seen.insert(candidate).inserted {
                deduped.append(candidate)
            }
        }

        struct Scored { let candidate: String; let score: Double }
        var scored = deduped
            .map { Scored(candidate: $0, score: scoreCandidate($0, correctAnswer)) }
            .filter { $0.score.isFinite }
        scored.sort { a, b in
            if a.score != b.score { return a.score < b.score }
            return a.candidate.count < b.candidate.count
        }

        var picked: [String] = []
        while picked.count < 3 && !scored.isEmpty {
            let windowCount = Swift.min(8, scored.count)
            let window = Array(scored.prefix(windowCount))
            let weights = window.enumerated().map { index, entry in
                1.0 / (entry.score + 0.05 + Double(index) * 0.04)
            }
            let chosen = rng.weightedPick(window, weights)
            picked.append(chosen.candidate)
            if let idx = scored.firstIndex(where: { $0.candidate == chosen.candidate }) {
                scored.remove(at: idx)
            }
        }

        if picked.count < 3 {
            for option in makeGenericFallbackChoices(correctAnswer) {
                if option != correctAnswer && !picked.contains(option) {
                    picked.append(option)
                }
                if picked.count >= 3 { break }
            }
        }

        precondition(picked.count >= 3, "Failed to build distractors for answer: \(correctAnswer)")
        return Array(picked.prefix(3))
    }

    /// Mirrors `buildChoices`.
    private static func buildChoices(_ correctAnswer: String, _ distractors: [String], _ correctIndex: Int, _ rng: SeededRNG) -> [String] {
        precondition(distractors.count >= 3, "buildChoices requires at least 3 distractors.")
        let shuffledDistractors = Array(rng.shuffle(distractors).prefix(3))
        var choices = [String](repeating: "", count: 4)
        choices[correctIndex] = correctAnswer

        var cursor = 0
        for i in 0..<4 where i != correctIndex {
            choices[i] = shuffledDistractors[cursor]
            cursor += 1
        }

        precondition(Set(choices).count == 4, "Choice set is not unique.")
        return choices
    }

    // MARK: Digit-wise slips

    /// Mirrors `additionWithoutCarry`.
    private static func additionWithoutCarry(_ a: Int, _ b: Int) -> Int {
        var x = a, y = b, place = 1, result = 0
        while x > 0 || y > 0 {
            let da = x % 10
            let db = y % 10
            result += ((da + db) % 10) * place
            place *= 10
            x /= 10
            y /= 10
        }
        return result
    }

    /// Mirrors `subtractionWithoutBorrow`.
    private static func subtractionWithoutBorrow(_ a: Int, _ b: Int) -> Int {
        var x = a, y = b, place = 1, result = 0
        while x > 0 || y > 0 {
            let da = x % 10
            let db = y % 10
            let digit = da >= db ? da - db : da + 10 - db
            result += digit * place
            place *= 10
            x /= 10
            y /= 10
        }
        return result
    }

    /// Mirrors `rangeForDifficulty`.
    private static func rangeFor(_ difficulty: OptiverDifficulty, _ easy: (Int, Int), _ medium: (Int, Int), _ hard: (Int, Int)) -> (Int, Int) {
        switch difficulty {
        case .easy: return easy
        case .medium: return medium
        case .hard: return hard
        }
    }
}
