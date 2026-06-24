//
//  AppState.swift
//  math
//
//  Shared, app-wide state injected via `.environment(...)`. Holds user
//  preferences (persisted to `UserDefaults`, mirroring the "@AppStorage for
//  simple preferences" guidance) and centralises session persistence into
//  SwiftData. Ephemeral quiz state lives in the per-screen view models, not here.
//

import Foundation
import SwiftData
import Observation

// MARK: - App State

@Observable
@MainActor
final class AppState {

    // MARK: Preference keys

    private enum Keys {
        static let haptics = "pref.hapticsEnabled"
        static let sound = "pref.soundEnabled"
        static let autoAdvance = "pref.autoAdvanceEnabled"
        static let defaultDuration = "pref.defaultDurationSeconds"
    }

    // MARK: Preferences

    /// Whether haptic feedback fires during drills.
    var hapticsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(hapticsEnabled, forKey: Keys.haptics)
            HapticService.shared.isEnabled = hapticsEnabled
        }
    }

    /// Whether tone feedback plays during drills.
    var soundEnabled: Bool {
        didSet {
            UserDefaults.standard.set(soundEnabled, forKey: Keys.sound)
            SoundService.shared.isEnabled = soundEnabled
        }
    }

    /// Whether a correct answer auto-advances (always true in the web app; kept
    /// configurable as a native enhancement).
    var autoAdvanceEnabled: Bool {
        didSet { UserDefaults.standard.set(autoAdvanceEnabled, forKey: Keys.autoAdvance) }
    }

    /// Default session length used to seed new setups.
    var defaultDurationSeconds: Int {
        didSet { UserDefaults.standard.set(defaultDurationSeconds, forKey: Keys.defaultDuration) }
    }

    // MARK: Init

    init() {
        let defaults = UserDefaults.standard
        // Register sensible defaults so first launch isn't all-off.
        defaults.register(defaults: [
            Keys.haptics: true,
            Keys.sound: true,
            Keys.autoAdvance: true,
            Keys.defaultDuration: 120
        ])

        self.hapticsEnabled = defaults.bool(forKey: Keys.haptics)
        self.soundEnabled = defaults.bool(forKey: Keys.sound)
        self.autoAdvanceEnabled = defaults.bool(forKey: Keys.autoAdvance)
        self.defaultDurationSeconds = defaults.integer(forKey: Keys.defaultDuration)

        HapticService.shared.isEnabled = hapticsEnabled
        SoundService.shared.isEnabled = soundEnabled
    }

    // MARK: Session persistence

    /// Persists a finished session and records any newly-earned milestones.
    /// Mirrors what the web app *intended* to do via Supabase but never wired.
    func recordSession(
        context: ModelContext,
        drillMode: DrillMode,
        op: String,
        milestoneId: String,
        score: Int,
        total: Int,
        accuracy: Double,
        durationSeconds: Int
    ) {
        let record = SessionRecord(
            drillMode: drillMode,
            op: op,
            milestoneId: milestoneId,
            score: score,
            total: total,
            accuracy: accuracy,
            durationSeconds: durationSeconds
        )
        context.insert(record)
        try? context.save()
    }

    /// Marks a milestone complete (idempotent).
    func completeMilestone(context: ModelContext, id: String) {
        let descriptor = FetchDescriptor<MilestoneCompletion>(
            predicate: #Predicate { $0.milestoneId == id }
        )
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }
        context.insert(MilestoneCompletion(milestoneId: id))
        try? context.save()
    }
}
