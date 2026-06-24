//
//  HapticService.swift
//  math
//
//  Centralised haptic feedback. The web app has no haptics (FEATURE_SUMMARY
//  §11); this is a native enhancement. Correct answers, wrong answers, and
//  streak milestones each get a distinct feel.
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Haptic Service

/// Thin wrapper over `UIFeedbackGenerator`. Generators are prepared lazily so
/// the first tap is low-latency. Safe to call from the main actor.
@MainActor
final class HapticService {

    static let shared = HapticService()

    private init() {}

    #if canImport(UIKit)
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let notification = UINotificationFeedbackGenerator()
    #endif

    /// Whether haptics are enabled (driven by user settings).
    var isEnabled = true

    // MARK: Events

    /// Light tap for a digit press.
    func tap() {
        guard isEnabled else { return }
        #if canImport(UIKit)
        lightImpact.impactOccurred()
        #endif
    }

    /// Success feel when an answer is correct.
    func correct() {
        guard isEnabled else { return }
        #if canImport(UIKit)
        notification.notificationOccurred(.success)
        #endif
    }

    /// Error feel when a submitted answer is wrong.
    func wrong() {
        guard isEnabled else { return }
        #if canImport(UIKit)
        notification.notificationOccurred(.error)
        #endif
    }

    /// Stronger feel when the user hits a streak milestone (every 5 correct).
    func streakMilestone() {
        guard isEnabled else { return }
        #if canImport(UIKit)
        rigidImpact.impactOccurred(intensity: 1.0)
        #endif
    }

    /// Warning feel when a per-question timeout fires.
    func timeout() {
        guard isEnabled else { return }
        #if canImport(UIKit)
        notification.notificationOccurred(.warning)
        #endif
    }

    /// Medium tap used for session completion.
    func complete() {
        guard isEnabled else { return }
        #if canImport(UIKit)
        mediumImpact.impactOccurred()
        #endif
    }

    /// Prepare generators ahead of an interactive session to reduce latency.
    func prepare() {
        #if canImport(UIKit)
        lightImpact.prepare()
        mediumImpact.prepare()
        rigidImpact.prepare()
        notification.prepare()
        #endif
    }
}
