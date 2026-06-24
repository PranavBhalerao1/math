//
//  DrillSessionView.swift
//  math
//
//  Drives the drill → results phase flow shared by every free-text mode,
//  mirroring the in-page phase machine in the web clients ("drilling" →
//  "results" → "drilling" | back to setup). On completion it persists the
//  session via SwiftData (an improvement over the web app, which never wired
//  persistence).
//

import SwiftUI
import SwiftData

// MARK: - Drill Session View

struct DrillSessionView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext

    let title: String
    var subtitle: String? = nil
    var headerBadge: String? = nil
    let op: String
    let drillMode: DrillMode
    /// Builds a fresh, configured drill (called for each new run).
    let makeDrill: () -> DrillViewModel
    /// Exits back to the setup screen.
    let onExit: () -> Void

    @State private var vm: DrillViewModel?
    @State private var phase: Phase = .loading
    @State private var finished: Finished?

    private enum Phase { case loading, drilling, results }

    private struct Finished {
        let score: Int
        let total: Int
        let accuracy: Double
        let duration: Int
        let attempts: [AttemptRecord]
    }

    var body: some View {
        ZStack {
            AppBackground()
            content
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if vm == nil { beginNewSession() } }
        .onDisappear { vm?.stop() }
    }

    // MARK: Content

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .loading:
            ProgressView().tint(Theme.accent)
        case .drilling:
            if let vm {
                DrillView(vm: vm, title: title, subtitle: subtitle, headerBadge: headerBadge)
            }
        case .results:
            if let finished {
                ResultsView(
                    score: finished.score,
                    total: finished.total,
                    durationSeconds: finished.duration,
                    attempts: finished.attempts,
                    title: "Session Complete",
                    subtitle: subtitle,
                    backLabel: "Change Setup",
                    onPracticeAgain: { beginNewSession() },
                    onBack: { onExit() }
                )
            }
        }
    }

    // MARK: Session lifecycle

    private func beginNewSession() {
        let model = makeDrill()
        let duration = model.totalDuration
        // Capture `duration` (a value) rather than `model` to avoid a retain
        // cycle through the closure stored on the view model.
        model.onComplete = { score, accuracy, attempts in
            handleComplete(score: score, accuracy: accuracy, attempts: attempts, duration: duration)
        }
        vm = model
        finished = nil
        phase = .drilling
        model.start()
    }

    private func handleComplete(score: Int, accuracy: Double, attempts: [AttemptRecord], duration: Int) {
        // Break the closure reference so the finished view model can deallocate.
        vm?.onComplete = nil
        finished = Finished(score: score, total: attempts.count, accuracy: accuracy,
                            duration: duration, attempts: attempts)

        appState.recordSession(
            context: modelContext,
            drillMode: drillMode,
            op: op,
            milestoneId: "",
            score: score,
            total: attempts.count,
            accuracy: accuracy,
            durationSeconds: duration
        )

        withAnimation(.snappy) { phase = .results }
    }
}
