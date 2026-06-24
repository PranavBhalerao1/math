//
//  MathFormatting.swift
//  math
//
//  Number/fraction formatting helpers ported 1:1 from `lib/optiverGenerator.ts`.
//  Kept in one place because both the Optiver generator and answer-comparison
//  logic depend on identical rounding/formatting behaviour.
//

import Foundation

// MARK: - Fraction

/// Rational value `n/d`. Mirrors the `Fraction` type in the source.
struct Fraction: Hashable {
    var n: Int
    var d: Int
}

// MARK: - Numeric Formatting

enum MathFormat {

    static let canonicalEighths: [Double] = [0.125, 0.375, 0.625, 0.875]

    /// JavaScript `Math.round`: rounds half **up** toward +∞ (so `-0.5 -> 0`),
    /// unlike Swift's default round-half-away-from-zero.
    private static func jsRound(_ value: Double) -> Double {
        (value + 0.5).rounded(.down)
    }

    /// Mirrors `roundTo`.
    static func roundTo(_ value: Double, _ decimals: Int) -> Double {
        let factor = pow(10.0, Double(decimals))
        return jsRound((value + Double.ulpOfOne) * factor) / factor
    }

    /// Mirrors `isCanonicalEighth`.
    static func isCanonicalEighth(_ value: Double) -> Bool {
        let absValue = abs(value)
        let frac = roundTo(absValue - absValue.rounded(.down), 3)
        return canonicalEighths.contains { abs(frac - $0) < 1e-9 }
    }

    /// Mirrors `formatDecimal(value, { maxDecimals, allowCanonicalEighths })`.
    static func formatDecimal(
        _ value: Double,
        maxDecimals: Int = 2,
        allowCanonicalEighths: Bool = false
    ) -> String {
        let baseMax = maxDecimals
        let resolvedMax = (allowCanonicalEighths && baseMax < 3 && isCanonicalEighth(value)) ? 3 : baseMax
        let rounded = roundTo(value, resolvedMax)
        let fixed = String(format: "%.\(resolvedMax)f", rounded)
        let trimmed = trimTrailingZeros(fixed)
        return trimmed == "-0" ? "0" : trimmed
    }

    /// Replicates the two `.replace` calls trimming trailing zeros in `formatDecimal`.
    private static func trimTrailingZeros(_ fixed: String) -> String {
        guard fixed.contains(".") else { return fixed }
        var result = fixed
        // Strip a pure ".000" style fractional part entirely.
        while result.hasSuffix("0") {
            result.removeLast()
        }
        if result.hasSuffix(".") {
            result.removeLast()
        }
        return result
    }

    /// Mirrors `gcd`.
    static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let t = y
            y = x % y
            x = t
        }
        return x == 0 ? 1 : x
    }

    /// Mirrors `simplifyFraction`.
    static func simplify(_ fraction: Fraction) -> Fraction {
        precondition(fraction.d != 0, "Fraction denominator cannot be zero.")
        let divisor = gcd(fraction.n, fraction.d)
        let sign = fraction.d < 0 ? -1 : 1
        return Fraction(n: (fraction.n / divisor) * sign, d: abs(fraction.d / divisor))
    }

    /// Mirrors `formatFraction`.
    static func formatFraction(_ fraction: Fraction) -> String {
        let simplified = simplify(fraction)
        if simplified.n == 0 { return "0" }
        if simplified.d == 1 { return String(simplified.n) }
        return "\(simplified.n)/\(simplified.d)"
    }

    /// Mirrors `formatFractionRaw`.
    static func formatFractionRaw(_ n: Int, _ d: Int) -> String {
        if d == 0 { return "0" }
        let sign = d < 0 ? -1 : 1
        let normalizedN = n * sign
        let normalizedD = abs(d)
        if normalizedN == 0 { return "0" }
        if normalizedD == 1 { return String(normalizedN) }
        return "\(normalizedN)/\(normalizedD)"
    }
}
