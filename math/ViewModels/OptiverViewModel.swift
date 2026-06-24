//
//  OptiverViewModel.swift
//  math
//
//  Native port of `components/OptiverTestClient.tsx`. Runs the fixed
//  80-question, 8-minute multiple-choice benchmark: build a test, lock on
//  selection, reveal correct/wrong briefly, auto-advance, and finish on
//  completion or timeout. Net score is `correct - wrong`.
//

import Foundation
import Observation

// MARK: - Run Metrics

/// Mirrors `RunMetrics`.
struct OptiverMetrics {
    var correct = 0
    var wrong = 0
    var unanswered = 80
    var answered = 0
    var score = 0
    var accuracy = 0.0
    var pacePerMinute = 0.0
}

// MARK: - Optiver View Model

@Observable
@MainActor
final class OptiverViewModel {

    // MARK: Constants (mirror the source module constants)

    static let totalQuestions = 80
    static let durationSeconds = 480
    static let advanceDelayMs = 150

    // MARK: State

    private(set) var test: OptiverTest?
    private(set) var currentIndex = 0
    private(set) var answers: [Int?] = Array(repeating: nil, count: OptiverViewModel.totalQuestions)
    private(set) var timeLeft = OptiverViewModel.durationSeconds
    private(set) var finished = false
    private(set) var isLocked = false
    private(set) var revealedChoice: Int?
    private(set) var attempts: [AttemptRecord] = []

    // MARK: Private

    private var clockTask: Task<Void, Never>?
    private var advanceTask: Task<Void, Never>?
    private var questionStartedAt = Date()

    // MARK: Derived

    var currentQuestion: OptiverQuestion? {
        guard let test, currentIndex < test.questions.count else { return nil }
        return test.questions[currentIndex]
    }

    var selectedIndex: Int? {
        guard currentIndex < answers.count else { return nil }
        return answers[currentIndex]
    }

    var totalQuestions: Int { test?.questions.count ?? 0 }

    var elapsedSeconds: Int { max(1, Self.durationSeconds - timeLeft) }

    /// MM:SS clock. Mirrors `formatClock`.
    var displayTime: String {
        String(format: "%02d:%02d", timeLeft / 60, timeLeft % 60)
    }

    /// Mirrors `computeMetrics`.
    var metrics: OptiverMetrics {
        guard let test else {
            return OptiverMetrics(correct: 0, wrong: 0, unanswered: Self.totalQuestions,
                                  answered: 0, score: 0, accuracy: 0, pacePerMinute: 0)
        }

        var correct = 0
        var wrong = 0
        for i in 0..<test.questions.count {
            guard let selected = answers[i] else { continue }
            if selected == test.questions[i].correctIndex { correct += 1 } else { wrong += 1 }
        }

        let answered = correct + wrong
        let unanswered = test.questions.count - answered
        let score = correct - wrong
        let accuracy = answered > 0 ? Double(correct) / Double(answered) : 0
        let elapsed = max(1, Self.durationSeconds - timeLeft)
        let pace = Double(answered) / (Double(elapsed) / 60.0)

        return OptiverMetrics(correct: correct, wrong: wrong, unanswered: unanswered,
                              answered: answered, score: score, accuracy: accuracy, pacePerMinute: pace)
    }

    // MARK: Lifecycle

    /// Builds a fresh test and starts the clock. Mirrors the mount effect.
    func start() {
        stopTimers()
        test = OptiverGenerator.buildOptiverTest()
        currentIndex = 0
        answers = Array(repeating: nil, count: Self.totalQuestions)
        timeLeft = Self.durationSeconds
        finished = false
        isLocked = false
        revealedChoice = nil
        attempts = []
        questionStartedAt = Date()
        HapticService.shared.prepare()
        startClock()
    }

    /// Mirrors `restartTest`.
    func restart() { start() }

    func stop() { stopTimers() }

    private func stopTimers() {
        clockTask?.cancel(); clockTask = nil
        advanceTask?.cancel(); advanceTask = nil
    }

    // MARK: Clock

    private func startClock() {
        clockTask?.cancel()
        clockTask = Task { [weak self] in
            while let self, !self.finished, self.timeLeft > 0 {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                guard !self.finished else { return }
                if self.timeLeft <= 1 {
                    self.timeLeft = 0
                    self.finishRun()
                } else {
                    self.timeLeft -= 1
                }
            }
        }
    }

    // MARK: Selection

    /// Mirrors `handleSelectChoice`.
    func selectChoice(_ choiceIndex: Int) {
        guard let question = currentQuestion else { return }
        guard !finished, !isLocked else { return }
        guard answers[currentIndex] == nil else { return }

        let timeTaken = Date().timeIntervalSince(questionStartedAt) * 1000
        let isCorrect = choiceIndex == question.correctIndex
        attempts.append(AttemptRecord(
            question: question.prompt,
            userAnswer: question.choices[choiceIndex],
            correct: isCorrect,
            timeTakenMs: timeTaken
        ))

        // Native feedback.
        if isCorrect {
            HapticService.shared.correct()
            SoundService.shared.correct()
        } else {
            HapticService.shared.wrong()
            SoundService.shared.wrong()
        }

        isLocked = true
        revealedChoice = choiceIndex
        answers[currentIndex] = choiceIndex

        advanceTask?.cancel()
        advanceTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(Self.advanceDelayMs))
            if Task.isCancelled { return }
            guard let self else { return }

            let completed = self.answers.allSatisfy { $0 != nil }
            if completed {
                self.revealedChoice = nil
                self.finishRun()
                return
            }
            self.revealedChoice = nil
            self.currentIndex = min(self.currentIndex + 1, self.totalQuestions - 1)
            self.isLocked = false
            self.questionStartedAt = Date()
        }
    }

    // MARK: Completion

    /// Mirrors `finishRun`.
    private func finishRun() {
        guard !finished else { return }
        advanceTask?.cancel(); advanceTask = nil
        isLocked = false
        revealedChoice = nil
        finished = true
        clockTask?.cancel(); clockTask = nil
        HapticService.shared.complete()
        SoundService.shared.complete()
    }
}
