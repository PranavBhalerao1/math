//
//  HomeView.swift
//  math
//
//  The dashboard. Ports `app/(app)/dashboard/page.tsx`: four primary action
//  tiles (Practice, Drill, Optiver, Learn) plus Progress and Statistics
//  summary cards. Progress shows the next milestone per operation, derived from
//  persisted completions and Optiver session scores.
//

import SwiftUI
import SwiftData

// MARK: - Home View

struct HomeView: View {
    @Query private var completions: [MilestoneCompletion]
    @Query(sort: \SessionRecord.createdAt, order: .reverse) private var sessions: [SessionRecord]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 2)

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 20) {
                    actionGrid
                    summaryCards
                }
                .padding(20)
            }
        }
        .navigationTitle("math")
    }

    // MARK: Completed milestones

    private var completedIds: Set<String> {
        var ids = Set(completions.map(\.milestoneId))
        let optiverSessions = sessions
            .filter { $0.drillMode == .optiver }
            .map { (score: Optional($0.score), isPerfect: $0.score >= 80) }
        ids.formUnion(Milestones.completedOptiverIds(sessions: optiverSessions))
        return ids
    }

    // MARK: Action grid

    private var actionGrid: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            ActionCard(title: "Practice", description: "Train times tables, fast sums, and core arithmetic.",
                       cta: "Start Practice", systemImage: "sum", tint: Theme.accent, route: .practiceMenu)
            ActionCard(title: "Drill", description: "Build a custom timed session with your own ranges.",
                       cta: "Start Drilling", systemImage: "scope", tint: Theme.opColor(.sub), route: .mixedDrill)
            ActionCard(title: "Optiver", description: "Jump into the fixed 80 in 8 benchmark challenge.",
                       cta: "Start Challenge", systemImage: "bolt.fill", tint: Theme.opColor(.optiver), route: .optiver)
            ActionCard(title: "Learn", description: "Read mental-math strategies and shortcuts.",
                       cta: "Start Learning", systemImage: "book.fill", tint: Theme.opColor(.mult), route: .learn)
        }
    }

    // MARK: Summary cards

    private var summaryCards: some View {
        VStack(spacing: 14) {
            progressCard
            statsCard
        }
    }

    private var progressCard: some View {
        NavigationLink(value: AppRoute.progress) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Progress").font(.title3.weight(.semibold)).foregroundStyle(Theme.foreground)
                Text("See what to tackle next for each operation.")
                    .font(.footnote).foregroundStyle(Theme.muted)
                VStack(spacing: 8) {
                    ForEach(MilestoneOp.allCases) { op in
                        let next = Milestones.nextMilestone(for: op, completedIds: completedIds)
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(op.label.uppercased()).font(.caption2).tracking(1.6).foregroundStyle(Theme.muted)
                                Text(next?.label ?? "All complete ✓")
                                    .font(.subheadline)
                                    .foregroundStyle(next == nil ? Theme.accent : Theme.foreground)
                            }
                            Spacer()
                            Image(systemName: "arrow.right").font(.caption).foregroundStyle(Theme.muted)
                        }
                        .padding(12)
                        .background(Theme.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .panelStrong()
        }
        .buttonStyle(.plain)
    }

    private var statsCard: some View {
        NavigationLink(value: AppRoute.stats) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Statistics").font(.title3.weight(.semibold)).foregroundStyle(Theme.foreground)
                Text("Check your practice volume, accuracy, and latest Optiver score.")
                    .font(.footnote).foregroundStyle(Theme.muted)
                if sessions.isEmpty {
                    Text("No data yet. Start practicing to see stats.")
                        .font(.subheadline).foregroundStyle(Theme.muted)
                        .padding(.top, 4)
                } else {
                    Text("\(sessions.count) sessions recorded")
                        .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.accent)
                        .padding(.top, 4)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .panelStrong()
        }
        .buttonStyle(.plain)
    }
}
