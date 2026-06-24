//
//  DrillViewModel.swift
//  math
//
//  Native port of `components/DrillEngine.tsx`. Drives every free-text drill
//  (milestone, mixed, and the four practice screens). Owns ephemeral session
//  state only; persistence is the caller's responsibility via `onComplete`.
//
//  Differences from the web version are additive native feedback: haptics,
//  tones, a correct-flash, a wrong-answer shake trigger, and a consecutive
//  streak used for milestone haptics. Core timing, scoring, and the
//  auto-advance rule are ported exactly.
//

import Foundation
import Observation

// MARK: - Drill State

/// State machine for the drill loop. Mirrors the implicit phases in
/// `DrillEngine.tsx` (running vs. "Finishing session...").
enum DrillState: Equatable {
    case idle
    case running
    case completed
    case noProblems
}

// MARK: - Drill Config

/// Everything the loop needs that isn't session state. Mirrors the relevant
/// props of `DrillEngine`.
struct DrillConfig {
    var durationSeconds: Int = 60
    /// `nil` disables the per-question cutoff; otherwise the seconds budget.
    var questionCutoffSeconds: Double? = nil
    var allowDecimal: Bool = false
    var allowNegative: Bool = false
    var autoAdvance: Bool = true

    /// Supplies the next problem given the current one (for no-repeat logic).
    /// Returning `nil` ends the session ("No problems available").
    var provideProblem: (GeneratedProblem?) -> GeneratedProblem?
}

// MARK: - Drill View Model

@Observable
@MainActor
final class DrillViewModel {

    // MARK: Published session state

    private(set) var state: DrillState = .idle
    private(set) var problem: GeneratedProblem?
    var inputValue: String = ""
    private(set) var timeLeft: Int
    private(set) var correct = 0
    private(set) var total = 0
    private(set) var questionTimeLeft: Double?
    private(set) var attempts: [AttemptRecord] = []

    // MARK: Native feedback signals (consumed by the View)

    /// Toggles on each correct answer to drive the green flash + checkmark.
    private(set) var flashCorrect = false
    /// Increments on each wrong submission to drive the keyframe shake.
    private(set) var shakeTrigger = 0
    /// Consecutive correct answers in the current session.
    private(set) var streak = 0

    // MARK: Callbacks

    /// Called once when the timer (or running out of problems) ends the session.
    var onComplete: ((_ score: Int, _ accuracy: Double, _ attempts: [AttemptRecord]) -> Void)?

    // MARK: Private

    private let config: DrillConfig
    private var clockTask: Task<Void, Never>?
    private var cutoffTask: Task<Void, Never>?
    private var flashTask: Task<Void, Never>?
    private var questionStartedAt = Date()
    private var didCallComplete = false

    // MARK: Init

    init(config: DrillConfig) {
        self.config = config
        self.timeLeft = config.durationSeconds
    }

    // MARK: Derived

    /// MM:SS clock. Mirrors `displayTime`.
    var displayTime: String {
        String(format: "%02d:%02d", timeLeft / 60, timeLeft % 60)
    }

    /// Whole-percent accuracy. Mirrors `accuracyPercent`.
    var accuracyPercent: Int {
        total > 0 ? Int(((Double(correct) / Double(total)) * 100).rounded()) : 0
    }

    /// Remaining cutoff fraction `0...1` for the progress bar. Mirrors `cutoffProgress`.
    var cutoffProgress: Double? {
        guard let cutoff = config.questionCutoffSeconds, cutoff > 0, let left = questionTimeLeft else { return nil }
        return max(0, min(1, left / cutoff))
    }

    var allowDecimal: Bool { config.allowDecimal }
    var allowNegative: Bool { config.allowNegative }

    /// Total configured session length (for the timer ring fraction).
    var totalDuration: Int { config.durationSeconds }

    // MARK: Lifecycle

    /// Begins (or restarts) a fresh session. Mirrors `resetDrill` + timer start.
    func start() {
        stopAllTimers()
        problem = config.provideProblem(nil)
        inputValue = ""
        timeLeft = config.durationSeconds
        correct = 0
        total = 0
        attempts = []
        streak = 0
        flashCorrect = false
        didCallComplete = false

        guard problem != nil else {
            state = .noProblems
            return
        }

        state = .running
        HapticService.shared.prepare()
        beginQuestion()
        startClock()
    }

    /// Cancels all running timers (call from `.onDisappear`).
    func stop() {
        stopAllTimers()
    }

    private func stopAllTimers() {
        clockTask?.cancel(); clockTask = nil
        cutoffTask?.cancel(); cutoffTask = nil
        flashTask?.cancel(); flashTask = nil
    }

    // MARK: Clock

    private func startClock() {
        clockTask?.cancel()
        clockTask = Task { [weak self] in
            while let self, self.state == .running, self.timeLeft > 0 {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                guard self.state == .running else { return }
                if self.timeLeft <= 1 {
                    self.timeLeft = 0
                    self.finish()
                } else {
                    self.timeLeft -= 1
                }
            }
        }
    }

    // MARK: Question lifecycle

    /// Marks the start of a question and (re)starts the cutoff timer.
    private func beginQuestion() {
        questionStartedAt = Date()
        resetCutoff()
    }

    private func resetCutoff() {
        cutoffTask?.cancel(); cutoffTask = nil
        guard let cutoff = config.questionCutoffSeconds, cutoff > 0 else {
            questionTimeLeft = nil
            return
        }
        questionTimeLeft = cutoff
        cutoffTask = Task { [weak self] in
            while let self, self.state == .running, let current = self.questionTimeLeft {
                try? await Task.sleep(for: .milliseconds(100))
                if Task.isCancelled { return }
                guard self.state == .running, self.questionTimeLeft != nil else { return }
                // Mirrors `Math.round((prev - 0.1) * 10) / 10`.
                let next = ((current - 0.1) * 10).rounded() / 10
                if next <= 0 {
                    self.handleTimeout()
                    return
                } else {
                    self.questionTimeLeft = next
                }
            }
        }
    }

    private func timeTakenMs() -> Double {
        Date().timeIntervalSince(questionStartedAt) * 1000
    }

    // MARK: Answer evaluation

    /// Mirrors `isAnswerCorrect` — finite parse within 0.0001 tolerance.
    private func isCorrect(_ raw: String) -> Bool {
        guard let problem else { return false }
        let trimmed = raw.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, let parsed = Double(trimmed), parsed.isFinite else { return false }
        return abs(parsed - problem.answer) < 0.0001
    }

    // MARK: Input handling

    /// Central input mutation. Mirrors `applyValueChange`: when the value
    /// becomes correct, auto-advance (if enabled).
    private func applyValue(_ transform: (String) -> String) {
        let resolved = transform(inputValue)
        guard state == .running else { inputValue = resolved; return }

        if config.autoAdvance && isCorrect(resolved) {
            handleCorrect(reason: .auto, input: resolved)
            inputValue = ""
        } else {
            inputValue = resolved
        }
    }

    /// Append a digit. Mirrors `appendDigit`.
    func appendDigit(_ digit: String) {
        HapticService.shared.tap()
        applyValue { $0 + digit }
    }

    /// Append a decimal point. Mirrors `appendDecimal`.
    func appendDecimal() {
        guard config.allowDecimal else { return }
        HapticService.shared.tap()
        applyValue { prev in
            if prev.contains(".") { return prev }
            if prev.isEmpty || prev == "-" { return prev + "0." }
            return prev + "."
        }
    }

    /// Toggle negative sign. Mirrors `toggleNegative`.
    func toggleNegative() {
        guard config.allowNegative else { return }
        HapticService.shared.tap()
        applyValue { prev in
            if prev.isEmpty { return "-" }
            return prev.hasPrefix("-") ? String(prev.dropFirst()) : "-" + prev
        }
    }

    /// Delete the last character. Mirrors `backspace`.
    func backspace() {
        HapticService.shared.tap()
        applyValue { String($0.dropLast()) }
    }

    /// Clear the field. Mirrors `clearAnswer`.
    func clear() {
        applyValue { _ in "" }
    }

    /// Explicit submit (Enter / Submit). Mirrors `submitCurrentAnswer`.
    func submit() {
        guard state == .running else { return }
        let trimmed = inputValue.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        if isCorrect(trimmed) {
            handleCorrect(reason: .submit, input: trimmed)
        } else {
            handleWrongSubmit()
        }
    }

    // MARK: Outcomes

    /// Mirrors `handleCorrectAnswer` + native feedback.
    private func handleCorrect(reason: AttemptReason, input: String) {
        guard state == .running, let problem else { return }

        let parsed = Double(input.trimmingCharacters(in: .whitespaces))
        attempts.append(AttemptRecord(
            question: problem.prompt,
            userAnswer: input,
            correct: true,
            timeTakenMs: timeTakenMs(),
            reason: reason
        ))

        correct += 1
        total += 1
        streak += 1

        // Native feedback.
        SoundService.shared.correct()
        if streak % 5 == 0 {
            HapticService.shared.streakMilestone()
        } else {
            HapticService.shared.correct()
        }
        triggerFlash()

        _ = parsed // parsed value mirrors the web event payload; unused downstream
        advanceProblem()
    }

    /// Mirrors `handleWrongSubmit` + native feedback.
    private func handleWrongSubmit() {
        guard state == .running, let problem else { return }

        attempts.append(AttemptRecord(
            question: problem.prompt,
            userAnswer: inputValue,
            correct: false,
            timeTakenMs: timeTakenMs(),
            reason: .submit
        ))

        total += 1
        streak = 0
        inputValue = ""

        // Native feedback.
        SoundService.shared.wrong()
        HapticService.shared.wrong()
        shakeTrigger += 1
    }

    /// Mirrors the question-timeout branch in the cutoff interval.
    private func handleTimeout() {
        guard state == .running, let problem else { return }

        attempts.append(AttemptRecord(
            question: problem.prompt,
            userAnswer: inputValue,
            correct: false,
            timeTakenMs: timeTakenMs(),
            reason: .timeout
        ))

        total += 1
        streak = 0
        inputValue = ""
        questionTimeLeft = nil
        HapticService.shared.timeout()
        advanceProblem()
    }

    /// Mirrors `advanceProblem` — fetch next, clear, flash, restart cutoff.
    private func advanceProblem() {
        let next = config.provideProblem(problem)
        problem = next
        inputValue = ""

        guard next != nil else {
            finish()
            return
        }
        beginQuestion()
    }

    private func triggerFlash() {
        flashTask?.cancel()
        flashCorrect = true
        flashTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(200))
            if Task.isCancelled { return }
            self?.flashCorrect = false
        }
    }

    // MARK: Completion

    /// Mirrors the completed effect — fires `onComplete` exactly once.
    private func finish() {
        guard !didCallComplete else { return }
        didCallComplete = true
        state = .completed
        stopAllTimers()

        let accuracy = total > 0 ? Double(correct) / Double(total) : 0
        HapticService.shared.complete()
        SoundService.shared.complete()
        onComplete?(correct, accuracy, attempts)
    }
}
