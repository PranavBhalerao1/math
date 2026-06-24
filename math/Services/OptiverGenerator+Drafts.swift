//
//  OptiverGenerator+Drafts.swift
//  math
//
//  The five per-family draft generators from `lib/optiverGenerator.ts`:
//  integer add/sub, integer mul/div, decimal ops, fraction ops, and
//  conversion / missing-number problems. Each returns a `DraftQuestion` with a
//  correct answer and a raw distractor pool that `selectDistractors` ranks.
//

import Foundation

extension OptiverGenerator {

    // MARK: Integer add/sub

    /// Mirrors `generateIntAddSubDraft`.
    static func generateIntAddSubDraft(_ difficulty: OptiverDifficulty, _ rng: SeededRNG) -> DraftQuestion {
        let (lo, hi) = rangeFor(difficulty, (12, 199), (80, 599), (150, 999))
        let isAddition = rng.nextFloat() < 0.55
        var a = rng.nextInt(lo, hi)
        var b = rng.nextInt(lo, hi)

        if !isAddition && a < b { swap(&a, &b) }

        let correctValue = isAddition ? a + b : a - b
        let carryBorrowSlip = isAddition ? additionWithoutCarry(a, b) : subtractionWithoutBorrow(a, b)
        let opConfusion = isAddition ? abs(a - b) : a + b

        let distractorPool = [
            String(carryBorrowSlip),
            String(opConfusion),
            String(correctValue + 1),
            String(correctValue + 2),
            String(max(0, correctValue - 1)),
            String(max(0, correctValue - 2)),
            String(correctValue + 10),
            String(max(0, correctValue - 10))
        ]

        return DraftQuestion(
            prompt: "\(a) \(isAddition ? "+" : "-") \(b)",
            family: .intAddSub,
            correctAnswer: String(correctValue),
            distractorPool: distractorPool
        )
    }

    // MARK: Integer mul/div

    /// Mirrors `generateIntMulDivDraft`.
    static func generateIntMulDivDraft(_ difficulty: OptiverDifficulty, _ rng: SeededRNG) -> DraftQuestion {
        let multiplicationChance: Double = difficulty == .easy ? 0.62 : (difficulty == .medium ? 0.56 : 0.5)
        let doMultiplication = rng.nextFloat() < multiplicationChance

        if doMultiplication {
            var a: Int
            var b: Int

            switch difficulty {
            case .easy:
                a = rng.nextInt(12, 99)
                b = rng.nextInt(11, 29)
            case .medium:
                a = rng.nextInt(25, 199)
                b = rng.nextInt(12, 39)
            case .hard:
                let anchors = [25, 40, 50, 75, 80, 96, 120, 125, 150, 175, 200, 240, 250]
                let multipliers = [12, 15, 16, 18, 20, 24, 25, 30]
                a = rng.pick(anchors)
                b = rng.pick(multipliers)
            }

            let correctValue = a * b
            let distractorPool = [
                String(a + b),
                String(a * (b + 1)),
                String(a * max(2, b - 1)),
                String((a + 1) * b),
                String(correctValue + a),
                String(max(1, correctValue - a)),
                String(correctValue * 10),
                String(max(1, Int((Double(correctValue) / 10).rounded())))
            ]

            return DraftQuestion(
                prompt: "\(a) x \(b)",
                family: .intMulDiv,
                correctAnswer: String(correctValue),
                distractorPool: distractorPool
            )
        }

        let divisorPoolEasy = [2, 3, 4, 5, 6, 8, 10, 12]
        let divisorPoolMedium = [2, 3, 4, 5, 6, 8, 10, 12, 16, 20, 25]
        let divisorPoolHard = [3, 4, 5, 6, 8, 10, 12, 16, 20, 25]
        let divisors = difficulty == .easy ? divisorPoolEasy : (difficulty == .medium ? divisorPoolMedium : divisorPoolHard)

        var divisor = 4
        var quotient = 12
        var dividend = 48
        let (minQ, maxQ) = rangeFor(difficulty, (8, 60), (12, 90), (15, 140))

        var attempt = 0
        while attempt < 120 {
            let candidateDivisor = rng.pick(divisors)
            let candidateQuotient = rng.nextInt(minQ, maxQ)
            let candidateDividend = candidateDivisor * candidateQuotient
            if candidateDividend >= 20 && candidateDividend <= 999 {
                divisor = candidateDivisor
                quotient = candidateQuotient
                dividend = candidateDividend
                break
            }
            attempt += 1
        }

        let reciprocalSlip = MathFormat.formatDecimal(Double(divisor) / Double(dividend), maxDecimals: 2, allowCanonicalEighths: true)
        let distractorPool = [
            String(quotient + 1),
            String(max(1, quotient - 1)),
            String(quotient + 2),
            String(max(1, quotient - 2)),
            String(Int((Double(dividend) / Double(divisor + 1)).rounded())),
            String(Int((Double(dividend) / Double(max(2, divisor - 1))).rounded())),
            String(quotient * 10),
            String(max(1, Int((Double(quotient) / 10).rounded()))),
            reciprocalSlip
        ]

        return DraftQuestion(
            prompt: "\(dividend) / \(divisor)",
            family: .intMulDiv,
            correctAnswer: String(quotient),
            distractorPool: distractorPool
        )
    }

    // MARK: Decimal helpers

    /// Mirrors `sampleDecimalOperand`.
    private static func sampleDecimalOperand(_ difficulty: OptiverDifficulty, _ rng: SeededRNG) -> Double {
        let easyPool = [0.2, 0.25, 0.4, 0.5, 0.6, 0.75, 0.8, 1.2, 1.5, 2.4, 2.5, 3.2]
        let mediumPool = easyPool + [4.5, 6.4, 7.5, 8.8, 9.6, 12.5]
        let hardPool = mediumPool + [0.125, 0.375, 0.625, 0.875, 1.125, 1.375]
        let pool = difficulty == .easy ? easyPool : (difficulty == .medium ? mediumPool : hardPool)
        return rng.pick(pool)
    }

    /// Mirrors `decimalCanUseRule`.
    private static func decimalCanUseRule(_ value: Double) -> Bool {
        if abs(value - MathFormat.roundTo(value, 2)) < 1e-9 { return true }
        return MathFormat.isCanonicalEighth(value)
    }

    /// Mirrors `formatDecimalForChoice`.
    private static func formatDecimalForChoice(_ value: Double) -> String {
        MathFormat.formatDecimal(value, maxDecimals: 2, allowCanonicalEighths: true)
    }

    // MARK: Decimal ops

    /// Mirrors `generateDecimalOpsDraft`.
    static func generateDecimalOpsDraft(_ difficulty: OptiverDifficulty, _ rng: SeededRNG) -> DraftQuestion {
        let template = rng.weightedPick(["addsub", "mul", "div"], [0.35, 0.3, 0.35])

        if template == "addsub" {
            let op = rng.nextFloat() < 0.5 ? "+" : "-"
            var a = sampleDecimalOperand(difficulty, rng)
            var b = sampleDecimalOperand(difficulty, rng)
            if op == "-" && a < b { swap(&a, &b) }

            let correctValue = op == "+" ? a + b : a - b
            let wrongOp = op == "+" ? a - b : a + b

            let distractorPool = [
                formatDecimalForChoice(wrongOp),
                formatDecimalForChoice(correctValue * 10),
                formatDecimalForChoice(correctValue / 10),
                formatDecimalForChoice(correctValue + 0.1),
                formatDecimalForChoice(max(0, correctValue - 0.1)),
                formatDecimalForChoice(correctValue + 0.01),
                formatDecimalForChoice(max(0, correctValue - 0.01)),
                formatDecimalForChoice(MathFormat.roundTo(correctValue, 1))
            ]

            return DraftQuestion(
                prompt: "\(formatDecimalForChoice(a)) \(op) \(formatDecimalForChoice(b))",
                family: .decimal,
                correctAnswer: formatDecimalForChoice(correctValue),
                distractorPool: distractorPool
            )
        }

        if template == "mul" {
            let useIntegerTimesDecimal = rng.nextFloat() < 0.55
            var a: Double
            var b: Double

            if useIntegerTimesDecimal {
                let (minInt, maxInt) = rangeFor(difficulty, (12, 120), (25, 240), (40, 360))
                a = Double(rng.nextInt(minInt, maxInt))
                b = rng.pick([0.2, 0.25, 0.4, 0.5, 0.75, 0.8, 1.25, 2.5])
            } else {
                a = sampleDecimalOperand(difficulty, rng)
                b = sampleDecimalOperand(difficulty, rng)
            }

            let correctValue = a * b
            let divideInstead = b != 0 ? a / b : correctValue

            let distractorPool = [
                formatDecimalForChoice(divideInstead),
                formatDecimalForChoice(correctValue * 10),
                formatDecimalForChoice(correctValue / 10),
                formatDecimalForChoice(a + b),
                formatDecimalForChoice(max(0, a - b)),
                formatDecimalForChoice(correctValue + 0.1),
                formatDecimalForChoice(max(0, correctValue - 0.1))
            ]

            return DraftQuestion(
                prompt: "\(formatDecimalForChoice(a)) x \(formatDecimalForChoice(b))",
                family: .decimal,
                correctAnswer: formatDecimalForChoice(correctValue),
                distractorPool: distractorPool
            )
        }

        // Division template.
        let divisorPool = [0.2, 0.25, 0.4, 0.5, 0.8, 1.25, 2.5]
        var divisor = 0.5
        var dividend = 100
        var correctValue = 200.0

        var attempt = 0
        while attempt < 200 {
            let candidateDivisor = rng.pick(divisorPool)
            let integerQuotient = rng.nextFloat() < 0.65
            if integerQuotient {
                let (qMin, qMax) = rangeFor(difficulty, (8, 80), (12, 140), (20, 200))
                let candidateQuotient = rng.nextInt(qMin, qMax)
                let candidateDividend = Double(candidateQuotient) * candidateDivisor
                if abs(candidateDividend - candidateDividend.rounded()) < 1e-9 {
                    let asInt = Int(candidateDividend.rounded())
                    if asInt >= 20 && asInt <= 999 && decimalCanUseRule(Double(candidateQuotient)) {
                        divisor = candidateDivisor
                        dividend = asInt
                        correctValue = Double(candidateQuotient)
                        break
                    }
                }
            } else {
                let candidateDividend = rng.nextInt(20, 999)
                let candidateValue = Double(candidateDividend) / candidateDivisor
                if candidateValue > 0 && candidateValue <= 250 && decimalCanUseRule(candidateValue) {
                    divisor = candidateDivisor
                    dividend = candidateDividend
                    correctValue = candidateValue
                    break
                }
            }
            attempt += 1
        }

        let reciprocalSlip = divisor / Double(dividend)
        let multiplyInstead = Double(dividend) * divisor
        let distractorPool = [
            formatDecimalForChoice(reciprocalSlip),
            formatDecimalForChoice(multiplyInstead),
            formatDecimalForChoice(correctValue * 10),
            formatDecimalForChoice(correctValue / 10),
            formatDecimalForChoice(correctValue + 1),
            formatDecimalForChoice(max(0, correctValue - 1)),
            formatDecimalForChoice(correctValue + 0.1),
            formatDecimalForChoice(max(0, correctValue - 0.1))
        ]

        return DraftQuestion(
            prompt: "\(dividend) / \(formatDecimalForChoice(divisor))",
            family: .decimal,
            correctAnswer: formatDecimalForChoice(correctValue),
            distractorPool: distractorPool
        )
    }

    // MARK: Fraction helpers

    /// Mirrors `pickFractionDenominator`.
    private static func pickFractionDenominator(_ difficulty: OptiverDifficulty, _ rng: SeededRNG) -> Int {
        let easy = [2, 3, 4, 5, 6, 8, 10, 12]
        let medium = [2, 3, 4, 5, 6, 8, 10, 12, 16, 20]
        let hard = allowedDenominators
        let pool = difficulty == .easy ? easy : (difficulty == .medium ? medium : hard)
        return rng.pick(pool)
    }

    /// Mirrors `randomFraction`.
    private static func randomFraction(_ difficulty: OptiverDifficulty, _ rng: SeededRNG, allowImproper: Bool) -> Fraction {
        let denominator = pickFractionDenominator(difficulty, rng)
        let maxNumerator = allowImproper ? denominator * 2 : denominator - 1
        let numerator = rng.nextInt(1, max(1, maxNumerator))
        return MathFormat.simplify(Fraction(n: numerator, d: denominator))
    }

    // MARK: Fraction ops

    /// Mirrors `generateFractionOpsDraft`.
    static func generateFractionOpsDraft(_ difficulty: OptiverDifficulty, _ rng: SeededRNG) -> DraftQuestion {
        let operation = rng.weightedPick(["+", "-", "x", "/"], [0.35, 0.25, 0.2, 0.2])
        let allowImproper = difficulty == .hard && rng.nextFloat() < 0.55

        var left = randomFraction(difficulty, rng, allowImproper: allowImproper)
        var right = randomFraction(difficulty, rng, allowImproper: allowImproper)
        if operation == "-" && Double(left.n) / Double(left.d) < Double(right.n) / Double(right.d) {
            swap(&left, &right)
        }

        var rawN = 0
        var rawD = 1
        switch operation {
        case "+":
            rawN = left.n * right.d + right.n * left.d
            rawD = left.d * right.d
        case "-":
            rawN = left.n * right.d - right.n * left.d
            rawD = left.d * right.d
        case "x":
            rawN = left.n * right.n
            rawD = left.d * right.d
        default:
            rawN = left.n * right.d
            rawD = left.d * right.n
        }

        let result = MathFormat.simplify(Fraction(n: rawN, d: rawD))
        let unsimplified = MathFormat.formatFractionRaw(rawN, rawD)
        var distractorPool: [String] = []

        if operation == "+" || operation == "-" {
            let opSign = operation == "+" ? 1 : -1
            distractorPool.append(contentsOf: [
                MathFormat.formatFractionRaw(left.n + opSign * right.n, (left.d + opSign * right.d) == 0 ? left.d : left.d + opSign * right.d),
                MathFormat.formatFractionRaw(left.n + opSign * right.n, left.d),
                unsimplified,
                MathFormat.formatFractionRaw(left.n * right.d + opSign * right.n * left.d, left.d + right.d),
                MathFormat.formatFractionRaw(left.n * right.d + opSign * right.n * left.d, max(left.d, right.d))
            ])
        } else if operation == "x" {
            distractorPool.append(contentsOf: [
                MathFormat.formatFractionRaw(left.n * right.n, left.d + right.d),
                MathFormat.formatFractionRaw(left.n * right.n, left.d),
                MathFormat.formatFractionRaw(left.n + right.n, left.d * right.d),
                MathFormat.formatFractionRaw(left.n * right.d, left.d * right.n),
                unsimplified
            ])
        } else {
            distractorPool.append(contentsOf: [
                MathFormat.formatFractionRaw(left.n * right.n, left.d * right.d),
                MathFormat.formatFractionRaw(rawD, rawN == 0 ? 1 : rawN),
                MathFormat.formatFractionRaw(left.d * right.n, (left.n * right.d) == 0 ? 1 : left.n * right.d),
                unsimplified,
                MathFormat.formatFractionRaw(left.n * right.d + 1, left.d * right.n)
            ])
        }

        return DraftQuestion(
            prompt: "\(MathFormat.formatFraction(left)) \(operation) \(MathFormat.formatFraction(right))",
            family: .fraction,
            correctAnswer: MathFormat.formatFraction(result),
            distractorPool: distractorPool
        )
    }

    // MARK: Conversion / missing

    /// Mirrors `DECIMAL_TO_FRACTION_POOL`.
    private static let decimalToFractionPool: [Fraction] = [
        Fraction(n: 1, d: 2), Fraction(n: 1, d: 4), Fraction(n: 3, d: 4),
        Fraction(n: 1, d: 5), Fraction(n: 2, d: 5), Fraction(n: 3, d: 5), Fraction(n: 4, d: 5),
        Fraction(n: 1, d: 8), Fraction(n: 3, d: 8), Fraction(n: 5, d: 8), Fraction(n: 7, d: 8),
        Fraction(n: 1, d: 10), Fraction(n: 3, d: 10), Fraction(n: 7, d: 10), Fraction(n: 9, d: 10),
        Fraction(n: 1, d: 20), Fraction(n: 3, d: 20), Fraction(n: 7, d: 20), Fraction(n: 9, d: 20), Fraction(n: 11, d: 20),
        Fraction(n: 3, d: 25), Fraction(n: 6, d: 25), Fraction(n: 9, d: 25), Fraction(n: 12, d: 25),
        Fraction(n: 5, d: 4), Fraction(n: 9, d: 8)
    ]

    /// Mirrors `decimalToRawFraction`.
    private static func decimalToRawFraction(_ decimalText: String) -> Fraction? {
        guard matches(decimalText, "^-?\\d+(\\.\\d+)?$") else { return nil }
        let negative = decimalText.hasPrefix("-")
        let body = negative ? String(decimalText.dropFirst()) : decimalText
        let parts = body.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        guard let whole = Int(parts[0]) else { return nil }
        let decimalPart = parts.count > 1 ? String(parts[1]) : ""
        if decimalPart.isEmpty {
            return Fraction(n: negative ? -whole : whole, d: 1)
        }
        let denominator = Int(pow(10.0, Double(decimalPart.count)))
        guard let decimalValue = Int(decimalPart) else { return nil }
        let numerator = whole * denominator + decimalValue
        return Fraction(n: negative ? -numerator : numerator, d: denominator)
    }

    /// Mirrors `generateConversionMissingDraft`.
    static func generateConversionMissingDraft(_ difficulty: OptiverDifficulty, _ rng: SeededRNG) -> DraftQuestion {
        let template = rng.weightedPick(
            ["fraction_to_decimal", "decimal_to_fraction", "missing_multiplier"],
            [0.4, 0.35, 0.25]
        )

        if template == "fraction_to_decimal" {
            let allowImproper = difficulty != .easy && rng.nextFloat() < 0.35
            let fraction = randomFraction(difficulty, rng, allowImproper: allowImproper)
            let value = Double(fraction.n) / Double(fraction.d)
            let rounded = MathFormat.roundTo(value, 2)
            let truncated = (value * 100).rounded(.down) / 100
            let ceiled = (value * 100).rounded(.up) / 100
            let reciprocal = fraction.n != 0 ? MathFormat.roundTo(Double(fraction.d) / Double(fraction.n), 2) : rounded

            let distractorPool = [
                MathFormat.formatDecimal(truncated, maxDecimals: 2),
                MathFormat.formatDecimal(ceiled, maxDecimals: 2),
                MathFormat.formatDecimal(reciprocal, maxDecimals: 2),
                MathFormat.formatDecimal(max(0, rounded - 0.01), maxDecimals: 2),
                MathFormat.formatDecimal(rounded + 0.01, maxDecimals: 2),
                MathFormat.formatDecimal(value, maxDecimals: 3, allowCanonicalEighths: true)
            ]

            return DraftQuestion(
                prompt: "Convert \(MathFormat.formatFraction(fraction)) to a decimal (round to 2 dp).",
                family: .decimal,
                correctAnswer: MathFormat.formatDecimal(rounded, maxDecimals: 2),
                distractorPool: distractorPool
            )
        }

        if template == "decimal_to_fraction" {
            let pool: [Fraction]
            switch difficulty {
            case .easy: pool = Array(decimalToFractionPool.prefix(16))
            case .medium: pool = Array(decimalToFractionPool.prefix(24))
            case .hard: pool = decimalToFractionPool
            }

            let fraction = MathFormat.simplify(rng.pick(pool))
            let value = Double(fraction.n) / Double(fraction.d)
            let decimalText = MathFormat.formatDecimal(value, maxDecimals: 2, allowCanonicalEighths: true)
            let raw = decimalToRawFraction(decimalText)
            let reciprocal = MathFormat.formatFractionRaw(fraction.d, fraction.n)

            let rawText: String
            if let raw, MathFormat.formatFraction(raw) != MathFormat.formatFraction(fraction) {
                rawText = MathFormat.formatFractionRaw(raw.n, raw.d)
            } else {
                rawText = MathFormat.formatFractionRaw(fraction.n * 2, fraction.d * 2)
            }

            let distractorPool = [
                rawText,
                reciprocal,
                MathFormat.formatFractionRaw(fraction.n + 1, fraction.d),
                MathFormat.formatFractionRaw(max(1, fraction.n - 1), fraction.d),
                MathFormat.formatFractionRaw(fraction.n, fraction.d + 1)
            ]

            return DraftQuestion(
                prompt: "Write \(decimalText) as a simplified fraction.",
                family: .fraction,
                correctAnswer: MathFormat.formatFraction(fraction),
                distractorPool: distractorPool
            )
        }

        // missing_multiplier
        let left = randomFraction(difficulty, rng, allowImproper: false)
        let answer = randomFraction(difficulty, rng, allowImproper: difficulty == .hard)
        let result = MathFormat.simplify(Fraction(n: left.n * answer.n, d: left.d * answer.d))
        let wrongNoInvert = MathFormat.simplify(Fraction(n: result.n * left.n, d: result.d * left.d))

        return DraftQuestion(
            prompt: "\(MathFormat.formatFraction(left)) x ? = \(MathFormat.formatFraction(result))",
            family: .fraction,
            correctAnswer: MathFormat.formatFraction(answer),
            distractorPool: [
                MathFormat.formatFraction(wrongNoInvert),
                MathFormat.formatFractionRaw(answer.d, answer.n),
                MathFormat.formatFractionRaw(answer.n * 2, answer.d * 2),
                MathFormat.formatFractionRaw(answer.n + 1, answer.d),
                MathFormat.formatFractionRaw(max(1, answer.n - 1), answer.d)
            ]
        )
    }

    /// Mirrors `generateQuestionDraft`.
    static func generateQuestionDraft(_ category: TemplateCategory, _ difficulty: OptiverDifficulty, _ rng: SeededRNG) -> DraftQuestion {
        switch category {
        case .intAddSub: return generateIntAddSubDraft(difficulty, rng)
        case .intMulDiv: return generateIntMulDivDraft(difficulty, rng)
        case .decimalOps: return generateDecimalOpsDraft(difficulty, rng)
        case .fractionOps: return generateFractionOpsDraft(difficulty, rng)
        case .conversionMissing: return generateConversionMissingDraft(difficulty, rng)
        }
    }
}
