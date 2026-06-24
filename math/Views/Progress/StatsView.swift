//
//  StatsView.swift
//  math
//
//  Session analytics. The web `/stats` was loaded with an empty array
//  (FEATURE_SUMMARY appendix — "Stats / analytics page: Empty"); the native app
//  fills it in from persisted SwiftData sessions: totals, accuracy, best
//  Optiver score, and a recent-session list.
//

import SwiftUI
import SwiftData

// MARK: - Stats View

struct StatsView: View {
    @Query(sort: \SessionRecord.createdAt, order: .reverse) private var sessions: [SessionRecord]

    var body: some View {
        ZStack {
            AppBackground()
            if sessions.isEmpty {
                emptyState
            } else {
                content
            }
        }
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Aggregates

    private var totalQuestions: Int { sessions.reduce(0) { $0 + $1.total } }
    private var totalCorrect: Int { sessions.reduce(0) { $0 + $1.score } }
    private var overallAccuracy: Int {
        totalQuestions > 0 ? Int((Double(totalCorrect) / Double(totalQuestions) * 100).rounded()) : 0
    }
    private var bestOptiver: Int? {
        sessions.filter { $0.drillMode == .optiver }.map(\.score).max()
    }

    // MARK: Content

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    StatCard(label: "Sessions", value: "\(sessions.count)")
                    StatCard(label: "Questions", value: "\(totalQuestions)")
                    StatCard(label: "Accuracy", value: "\(overallAccuracy)%")
                    StatCard(label: "Best Optiver", value: bestOptiver.map { "\($0)" } ?? "—")
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionLabel(text: "Recent sessions")
                    ForEach(Array(sessions.prefix(20)), id: \.id) { session in
                        sessionRow(session)
                    }
                }
                .padding(18)
                .panelStrong()
            }
            .padding(20)
        }
    }

    private func sessionRow(_ session: SessionRecord) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(modeLabel(session)).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.foreground)
                Text(session.createdAt, format: .dateTime.month().day().hour().minute())
                    .font(.caption).foregroundStyle(Theme.muted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("\(session.score) / \(session.total)")
                    .font(.subheadline.monospacedDigit()).foregroundStyle(Theme.accent)
                Text("\(Int((session.accuracy * 100).rounded()))%")
                    .font(.caption.monospacedDigit()).foregroundStyle(Theme.muted)
            }
        }
        .padding(.vertical, 8)
    }

    private func modeLabel(_ session: SessionRecord) -> String {
        if session.opRaw == "mixed" { return "Mixed Drill" }
        if session.drillMode == .optiver { return "Optiver 80 in 8" }
        return MilestoneOp(rawValue: session.opRaw)?.label ?? session.drillMode.rawValue.capitalized
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "chart.bar.xaxis").font(.largeTitle).foregroundStyle(Theme.muted)
            Text("No data yet").font(.headline).foregroundStyle(Theme.foreground)
            Text("Start practicing to see your stats.").font(.footnote).foregroundStyle(Theme.muted)
        }
        .padding(40)
    }
}
