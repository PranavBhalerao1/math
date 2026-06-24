//
//  ProgressView.swift
//  math
//
//  The milestone progress matrix. Ports `ProgressPageClient.tsx`: one section
//  per operation showing completed/next state across the 339-entry catalogue.
//  Completions come from SwiftData; Optiver badges are derived from session
//  scores. Tapping a milestone (non-Optiver) toggles its completion — the
//  native equivalent of the unwired web milestone tracking.
//

import SwiftUI
import SwiftData

// MARK: - Progress Overview

struct MilestoneProgressView: View {
    @Query private var completions: [MilestoneCompletion]
    @Query private var sessions: [SessionRecord]

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(MilestoneOp.allCases) { op in
                        NavigationLink(value: AppRoute.progressDetail(op)) {
                            opSummaryCard(op)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Progress")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var completedIds: Set<String> {
        var ids = Set(completions.map(\.milestoneId))
        let optiverSessions = sessions
            .filter { $0.drillMode == .optiver }
            .map { (score: Optional($0.score), isPerfect: $0.score >= 80) }
        ids.formUnion(Milestones.completedOptiverIds(sessions: optiverSessions))
        return ids
    }

    private func opSummaryCard(_ op: MilestoneOp) -> some View {
        let all = Milestones.milestones(for: op)
        let done = all.filter { completedIds.contains($0.id) }.count
        let next = Milestones.nextMilestone(for: op, completedIds: completedIds)
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(op.label).font(.title3.weight(.semibold)).foregroundStyle(Theme.foreground)
                Spacer()
                Text("\(done) / \(all.count)").font(.subheadline.monospacedDigit()).foregroundStyle(Theme.muted)
            }
            ProgressBar(fraction: all.isEmpty ? 0 : Double(done) / Double(all.count), tint: Theme.opColor(op))
            Text(next.map { "Next: \($0.label)" } ?? "All complete ✓")
                .font(.footnote)
                .foregroundStyle(next == nil ? Theme.accent : Theme.muted)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .panel()
    }
}

// MARK: - Progress Bar

struct ProgressBar: View {
    let fraction: Double
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.border)
                Capsule().fill(tint).frame(width: max(0, geo.size.width * fraction))
                    .animation(.snappy, value: fraction)
            }
        }
        .frame(height: 8)
    }
}

// MARK: - Detail

struct MilestoneDetailView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query private var completions: [MilestoneCompletion]
    @Query private var sessions: [SessionRecord]

    let op: MilestoneOp

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(Milestones.milestones(for: op)) { milestone in
                        MilestoneRow(
                            milestone: milestone,
                            completed: completedIds.contains(milestone.id),
                            toggleable: op != .optiver,
                            onToggle: { toggle(milestone) }
                        )
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(op.label)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var completedIds: Set<String> {
        var ids = Set(completions.map(\.milestoneId))
        let optiverSessions = sessions
            .filter { $0.drillMode == .optiver }
            .map { (score: Optional($0.score), isPerfect: $0.score >= 80) }
        ids.formUnion(Milestones.completedOptiverIds(sessions: optiverSessions))
        return ids
    }

    private func toggle(_ milestone: Milestone) {
        // Optiver milestones are derived, not manually toggled.
        guard op != .optiver else { return }
        if let existing = completions.first(where: { $0.milestoneId == milestone.id }) {
            modelContext.delete(existing)
            try? modelContext.save()
        } else {
            appState.completeMilestone(context: modelContext, id: milestone.id)
        }
    }
}

// MARK: - Milestone Row

struct MilestoneRow: View {
    let milestone: Milestone
    let completed: Bool
    let toggleable: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(completed ? Theme.accent : Theme.muted.opacity(0.5))
                VStack(alignment: .leading, spacing: 3) {
                    Text(milestone.label).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.foreground)
                    Text(milestone.description).font(.caption).foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Text(milestone.id).font(.caption2.monospaced()).foregroundStyle(Theme.muted.opacity(0.6))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .panel(cornerRadius: 16)
        }
        .buttonStyle(.plain)
        .disabled(!toggleable)
    }
}
