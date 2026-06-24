//
//  ResultsView.swift
//  math
//
//  Post-session summary. Ports `components/ResultsScreen.tsx`: the headline,
//  the six-stat grid (with count-up animation), an optional mode-specific
//  panel, the per-question breakdown, and the action buttons. Adds a confetti
//  celebration on appear.
//

import SwiftUI

// MARK: - Time formatting

enum ResultFormat {
    /// Mirrors `formatTime`.
    static func time(_ ms: Double) -> String {
        if ms < 1000 { return "\(Int(ms.rounded()))ms" }
        return String(format: "%.1fs", ms / 1000)
    }
}

// MARK: - Results View

struct ResultsView<Extra: View>: View {
    let score: Int
    let total: Int
    let durationSeconds: Int
    let attempts: [AttemptRecord]
    var title: String = "Session Complete"
    var subtitle: String?
    let onPracticeAgain: () -> Void
    let onBack: () -> Void
    var backLabel: String = "Change Setup"
    @ViewBuilder var extra: () -> Extra

    @State private var showConfetti = true

    // MARK: Derived stats (mirror ResultsScreen)

    private var accuracy: Int { total > 0 ? Int(((Double(score) / Double(total)) * 100).rounded()) : 0 }
    private var avgMs: Double? { total > 0 ? (Double(durationSeconds) * 1000) / Double(total) : nil }
    private var timed: [Double] { attempts.map(\.timeTakenMs).filter { $0 > 0 } }
    private var fastestMs: Double? { timed.min() }
    private var slowestMs: Double? { timed.max() }

    private var stats: [(String, String)] {
        [
            ("Score", "\(score) / \(total)"),
            ("Accuracy", "\(accuracy)%"),
            ("Time", "\(durationSeconds)s"),
            ("Avg / question", avgMs.map(ResultFormat.time) ?? "—"),
            ("Fastest", fastestMs.map(ResultFormat.time) ?? "—"),
            ("Slowest", slowestMs.map(ResultFormat.time) ?? "—")
        ]
    }

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    headerSection
                    statsSection
                    extra()
                    if !attempts.isEmpty { breakdownSection }
                    actionButtons
                }
                .padding(20)
            }

            if showConfetti {
                ConfettiView()
                    .transition(.opacity)
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(2.8))
            withAnimation { showConfetti = false }
        }
    }

    // MARK: Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(text: title)
            HStack(spacing: 6) {
                CountUpNumber(target: score, suffix: "", font: .system(size: 30, weight: .bold, design: .rounded), color: Theme.foreground)
                Text("correct in \(durationSeconds)s")
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
            }
            if let subtitle {
                Text(subtitle).font(.footnote).foregroundStyle(Theme.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Stats grid

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel(text: "Stats")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                ForEach(stats, id: \.0) { item in
                    StatCard(label: item.0, value: item.1)
                }
            }
        }
        .padding(18)
        .panelStrong()
    }

    // MARK: Breakdown

    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Question Breakdown")
            VStack(spacing: 0) {
                ForEach(Array(attempts.enumerated()), id: \.element.id) { index, attempt in
                    AttemptRow(index: index + 1, attempt: attempt)
                    if index < attempts.count - 1 {
                        Divider().overlay(Theme.border)
                    }
                }
            }
        }
        .padding(18)
        .panelStrong()
    }

    // MARK: Actions

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button("Practice Again", action: onPracticeAgain)
                .buttonStyle(PrimaryButtonStyle())
            Button(backLabel, action: onBack)
                .buttonStyle(SecondaryButtonStyle())
        }
    }
}

// MARK: - Convenience (no extra panel)

extension ResultsView where Extra == EmptyView {
    init(
        score: Int,
        total: Int,
        durationSeconds: Int,
        attempts: [AttemptRecord],
        title: String = "Session Complete",
        subtitle: String? = nil,
        backLabel: String = "Change Setup",
        onPracticeAgain: @escaping () -> Void,
        onBack: @escaping () -> Void
    ) {
        self.init(
            score: score, total: total, durationSeconds: durationSeconds, attempts: attempts,
            title: title, subtitle: subtitle, onPracticeAgain: onPracticeAgain, onBack: onBack,
            backLabel: backLabel, extra: { EmptyView() }
        )
    }
}

// MARK: - Attempt Row

private struct AttemptRow: View {
    let index: Int
    let attempt: AttemptRecord

    var body: some View {
        HStack(spacing: 12) {
            Text("\(index)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(Theme.muted)
                .frame(width: 28, alignment: .leading)
            Text(attempt.question)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.foreground)
            Spacer()
            Text(attempt.userAnswer.isEmpty ? "—" : attempt.userAnswer)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(Theme.muted)
            Image(systemName: attempt.correct ? "checkmark" : "xmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(attempt.correct ? Theme.accent : Theme.wrong)
                .frame(width: 18)
            Text(ResultFormat.time(attempt.timeTakenMs))
                .font(.caption.monospacedDigit())
                .foregroundStyle(Theme.muted)
                .frame(width: 52, alignment: .trailing)
        }
        .padding(.vertical, 10)
    }
}
