//
//  SeededRNG.swift
//  math
//
//  Faithful port of the `createRng` mulberry32 generator in
//  `lib/optiverGenerator.ts`. The Optiver test builder relies on this exact
//  arithmetic so that its 80-question constraint solver behaves identically to
//  the web version. All operations use UInt32 wrapping arithmetic to mirror
//  JavaScript's `>>> 0`, `Math.imul`, and ToInt32 coercion.
//

import Foundation

// MARK: - Seeded RNG

/// Deterministic pseudo-random generator matching the web app's `Rng`.
final class SeededRNG {

    // MARK: State

    private var state: UInt32

    // MARK: Init

    /// Create a generator from an optional string/number seed. Passing `nil`
    /// seeds from the current time (mirroring `Date.now()` in the source).
    init(seed: SeedValue? = nil) {
        self.state = SeededRNG.normalizeSeed(seed)
    }

    // MARK: Seeding

    /// Accepted seed kinds, mirroring `seed?: string | number`.
    enum SeedValue {
        case string(String)
        case number(Int)
    }

    /// FNV-1a hash, ported from `hashStringSeed`.
    private static func hashStringSeed(_ seed: String) -> UInt32 {
        var hash: UInt32 = 2166136261
        for scalar in seed.unicodeScalars {
            // charCodeAt returns UTF-16 code units; for the seeds we use
            // (UUID-like strings) these are all in the BMP and equal the scalar.
            hash ^= UInt32(scalar.value & 0xFFFF)
            hash = hash &* 16777619
        }
        return hash
    }

    /// Mirrors `normalizeSeed`.
    private static func normalizeSeed(_ seed: SeedValue?) -> UInt32 {
        switch seed {
        case let .number(value):
            let normalized = UInt32(truncatingIfNeeded: value)
            return normalized == 0 ? 1 : normalized
        case let .string(value):
            let hashed = hashStringSeed(value)
            return hashed == 0 ? 1 : hashed
        case .none:
            let now = UInt32(truncatingIfNeeded: Int(Date().timeIntervalSince1970 * 1000))
            return now == 0 ? 1 : now
        }
    }

    // MARK: Core

    /// Returns a float in `[0, 1)`. Faithful port of `nextFloat`.
    func nextFloat() -> Double {
        state = state &+ 0x6d2b79f5
        var t = state
        t = (t ^ (t >> 15)) &* (t | 1)
        t ^= t &+ ((t ^ (t >> 7)) &* (t | 61))
        let result = t ^ (t >> 14)
        return Double(result) / 4294967296.0
    }

    /// Returns an integer in `[min, max]`. Faithful port of `nextInt`.
    func nextInt(_ min: Int, _ max: Int) -> Int {
        precondition(max >= min, "Invalid nextInt range: min=\(min) max=\(max)")
        return Int(Double(nextFloat()) * Double(max - min + 1)) + min
    }

    /// Picks a random element. Faithful port of `pick`.
    func pick<T>(_ items: [T]) -> T {
        precondition(!items.isEmpty, "Cannot pick from an empty array.")
        return items[nextInt(0, items.count - 1)]
    }

    /// Fisher–Yates shuffle. Faithful port of `shuffle`.
    func shuffle<T>(_ items: [T]) -> [T] {
        var copy = items
        var i = copy.count - 1
        while i > 0 {
            let j = nextInt(0, i)
            copy.swapAt(i, j)
            i -= 1
        }
        return copy
    }
}

// MARK: - Weighted Pick

extension SeededRNG {
    /// Weighted random selection. Faithful port of the module-level
    /// `weightedPick` helper in `lib/optiverGenerator.ts`.
    func weightedPick<T>(_ items: [T], _ weights: [Double]) -> T {
        precondition(!items.isEmpty && items.count == weights.count,
                     "weightedPick requires non-empty arrays of equal length.")

        let safeWeights = weights.map { $0 > 0 ? $0 : 0 }
        let total = safeWeights.reduce(0, +)
        if total <= 0 {
            return pick(items)
        }

        var roll = nextFloat() * total
        for i in 0..<items.count {
            roll -= safeWeights[i]
            if roll <= 0 {
                return items[i]
            }
        }
        return items[items.count - 1]
    }
}
