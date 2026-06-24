//
//  OptiverQuizView.swift
//  math
//
//  The Optiver "80 in 8" multiple-choice benchmark UI, porting
//  `OptiverTestClient.tsx`: timer + progress header, the question prompt, four
//  answer tiles with a brief correct/wrong reveal, and a results screen with
//  the net-score panel. Persists the run (using correct count as the score, so
//  Optiver milestones unlock correctly).
//

import SwiftUI
import SwiftData

// MARK: - Optiver Quiz View

struct OptiverQuizView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var vm = OptiverViewModel()
    @State private var savedThisRun = false

    var body: some View {
        ZStack {
            AppBackground()
            content
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if vm.test == nil { vm.start() } }
        .onDisappear { vm.stop() }
        .onChange(of: vm.finished) { _, finished in
            if finished { persistIfNeeded() }
        }
    }

    // MARK: Content

    @ViewBuilder
    private var content: some View {
        if vm.test == nil {
            loading
        } else if vm.finished {
            results
        } else {
            running
        }
    }

    private var loading: some View {
        VStack(spacing: 10) {
            ProgressView().tint(Theme.accent)
            Text("Building your Optiver set…")
                .font(.headline)
                .foregroundStyle(Theme.foreground)
        }
    }

    // MARK: Running

    private var running: some View {
        ScrollView {
            VStack(spacing: 22) {
                header
                questionCard
                choices
            }
            .padding(20)
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            TimerRingView(timeLeft: vm.timeLeft, total: OptiverViewModel.durationSeconds, label: vm.displayTime)
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                SectionLabel(text: "Progress")
                Text("\(min(vm.currentIndex + 1, vm.totalQuestions)) / \(vm.totalQuestions)")
                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Theme.foreground)
            }
        }
    }

    @ViewBuilder
    private var questionCard: some View {
        if let question = vm.currentQuestion {
            VStack(alignment: .leading, spacing: 10) {
                SectionLabel(text: "Question")
                Text(question.prompt)
                    .font(.system(size: 40, weight: .semibold, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(Theme.foreground)
                    .id(question.id)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(Theme.background.opacity(0.2), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(Theme.border, lineWidth: 1))
            .animation(.snappy(duration: 0.2), value: question.id)
        }
    }

    @ViewBuilder
    private var choices: some View {
        if let question = vm.currentQuestion {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                ForEach(Array(question.choices.enumerated()), id: \.offset) { index, choice in
                    OptiverChoiceTile(
                        choice: choice,
                        state: tileState(index: index, question: question),
                        disabled: vm.isLocked || vm.selectedIndex != nil,
                        action: { vm.selectChoice(index) }
                    )
                }
            }
        }
    }

    private func tileState(index: Int, question: OptiverQuestion) -> OptiverChoiceTile.RevealState {
        guard let revealed = vm.revealedChoice else { return .idle }
        if index == question.correctIndex { return .correct }
        if index == revealed { return .wrong }
        return .dimmed
    }

    // MARK: Results

    private var results: some View {
        let metrics = vm.metrics
        return ResultsView(
            score: metrics.correct,
            total: metrics.answered,
            durationSeconds: vm.elapsedSeconds,
            attempts: vm.attempts,
            title: "Results",
            subtitle: "Optiver 80 in 8",
            onPracticeAgain: {
                savedThisRun = false
                vm.restart()
            },
            onBack: { dismiss() },
            backLabel: "Back to Drill",
            extra: { optiverScorePanel(metrics) }
        )
    }

    private func optiverScorePanel(_ metrics: OptiverMetrics) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel(text: "Optiver Score")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                StatCard(label: "Net Score", value: "\(metrics.score)")
                StatCard(label: "Correct", value: "\(metrics.correct)")
                StatCard(label: "Wrong", value: "\(metrics.wrong)")
                StatCard(label: "Unanswered", value: "\(metrics.unanswered)")
            }
            Text(String(format: "Pace: %.1f answered / min", metrics.pacePerMinute))
                .font(.footnote)
                .foregroundStyle(Theme.muted)
        }
        .padding(18)
        .panelStrong()
    }

    // MARK: Persistence

    private func persistIfNeeded() {
        guard !savedThisRun else { return }
        savedThisRun = true
        let metrics = vm.metrics
        appState.recordSession(
            context: modelContext,
            drillMode: .optiver,
            op: MilestoneOp.optiver.rawValue,
            milestoneId: "",
            score: metrics.correct,
            total: metrics.answered,
            accuracy: metrics.accuracy,
            durationSeconds: vm.elapsedSeconds
        )
    }
}

// MARK: - Choice Tile

struct OptiverChoiceTile: View {
    enum RevealState { case idle, correct, wrong, dimmed }

    let choice: String
    let state: RevealState
    let disabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(choice)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .foregroundStyle(textColor)
                .frame(maxWidth: .infinity, minHeight: 70)
                .padding(8)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .background(background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(border, lineWidth: 1))
                .opacity(state == .dimmed ? 0.9 : 1)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .animation(.easeOut(duration: 0.15), value: state)
    }

    private var background: Color {
        switch state {
        case .correct: return Theme.accent.opacity(0.15)
        case .wrong: return Theme.wrong.opacity(0.15)
        case .idle, .dimmed: return Theme.background.opacity(0.2)
        }
    }

    private var border: Color {
        switch state {
        case .correct: return Theme.accent.opacity(0.8)
        case .wrong: return Theme.wrong.opacity(0.8)
        case .idle, .dimmed: return Theme.border
        }
    }

    private var textColor: Color {
        switch state {
        case .correct: return Theme.accentStrong
        case .wrong: return Theme.wrong
        case .idle, .dimmed: return Theme.foreground
        }
    }
}
