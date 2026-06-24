//
//  SessionRecord.swift
//  math
//
//  SwiftData persistence. The web app defined a `Session` type
//  (`types/index.ts`) and wired Supabase keys but never persisted anything
//  (FEATURE_SUMMARY §8 — "localStorage / cookies: Not used"). The native app
//  improves on this by actually persisting completed sessions locally with
//  SwiftData so the Progress and Stats screens have real data to show.
//

import Foundation
import SwiftData

// MARK: - Session Record

/// A completed drill/practice/optiver session. Superset of the web `Session`
/// type — adds `total`, `op`, and a persisted attempt count so the stats
/// screen can compute volume and accuracy without a backend.
@Model
final class SessionRecord {
    /// Stable identifier (named `uuid` to avoid colliding with the
    /// `Identifiable.id` that `PersistentModel` already provides).
    @Attribute(.unique) var uuid: UUID

    /// Which mode produced this session (raw value of `DrillMode`).
    var drillModeRaw: String

    /// Operation drilled (raw value of `MilestoneOp`); `"mixed"` when blended.
    var opRaw: String

    /// Milestone this session was associated with, if any.
    var milestoneId: String

    /// Correct-answer count.
    var score: Int

    /// Total questions attempted.
    var total: Int

    /// Accuracy in `0...1`.
    var accuracy: Double

    /// Configured session length in seconds.
    var durationSeconds: Int

    /// When the session finished.
    var createdAt: Date

    init(
        uuid: UUID = UUID(),
        drillMode: DrillMode,
        op: String,
        milestoneId: String,
        score: Int,
        total: Int,
        accuracy: Double,
        durationSeconds: Int,
        createdAt: Date = .now
    ) {
        self.uuid = uuid
        self.drillModeRaw = drillMode.rawValue
        self.opRaw = op
        self.milestoneId = milestoneId
        self.score = score
        self.total = total
        self.accuracy = accuracy
        self.durationSeconds = durationSeconds
        self.createdAt = createdAt
    }

    // MARK: Derived

    var drillMode: DrillMode { DrillMode(rawValue: drillModeRaw) ?? .addition }
}

// MARK: - Milestone Completion

/// Records a milestone the user has explicitly completed. Optiver milestones
/// are additionally derived from session scores (see `Milestone.completedOptiverIds`).
@Model
final class MilestoneCompletion {
    @Attribute(.unique) var milestoneId: String
    var completedAt: Date

    init(milestoneId: String, completedAt: Date = .now) {
        self.milestoneId = milestoneId
        self.completedAt = completedAt
    }
}
