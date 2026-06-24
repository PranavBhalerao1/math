//
//  AttemptRecord.swift
//  math
//
//  Per-question outcome captured during a session. Mirrors the `AttemptRecord`
//  type in `ResultsScreen.tsx` and the `DrillAttemptEvent` emitted by
//  `DrillEngine.tsx`.
//

import Foundation

// MARK: - Attempt Reason

/// Why an attempt was recorded. Mirrors `DrillAttemptReason` in
/// `DrillEngine.tsx` (`"submit" | "auto" | "timeout"`).
enum AttemptReason: String, Codable, Hashable {
    case submit
    case auto
    case timeout
}

// MARK: - Attempt Record

/// A single answered (or timed-out) question. This is the ephemeral, in-memory
/// record used to build the results breakdown table.
struct AttemptRecord: Identifiable, Hashable {
    let id = UUID()

    /// The question prompt, e.g. `"23 + 45"`.
    let question: String

    /// The user's raw input string.
    let userAnswer: String

    /// Whether the answer matched within floating-point tolerance.
    let correct: Bool

    /// Milliseconds from question display to answer.
    let timeTakenMs: Double

    /// Why the attempt ended.
    var reason: AttemptReason = .submit
}
