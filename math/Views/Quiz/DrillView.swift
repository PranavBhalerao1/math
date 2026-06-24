//
//  DrillView.swift
//  math
//
//  The running free-text drill UI. Ports the `DrillEngine.tsx` layout: a header
//  with the animated timer ring + live score, the flashing problem prompt, the
//  optional cutoff bar, and the custom numpad. Landscape moves the numpad to
//  the side (per the native-enhancement requirements). Hardware-keyboard input
//  is captured via `@FocusState` + `.onKeyPress` with no system keyboard.
//

import SwiftUI

// MARK: - Drill View

struct DrillView: View {
    @Bindable var vm: DrillViewModel
    let title: String
    var subtitle: String? = nil
    var headerBadge: String? = nil

    @FocusState private var keyboardFocused: Bool

    var body: some View {
        GeometryReader { geo in
            let landscape = geo.size.width > geo.size.height

            Group {
                if landscape {
                    landscapeLayout
                } else {
                    portraitLayout
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .focusable()
            .focused($keyboardFocused)
            .onKeyPress(action: handleKeyPress)
            .onAppear { keyboardFocused = true }
        }
    }

    // MARK: Layouts

    private var portraitLayout: some View {
        ScrollView {
            VStack(spacing: 22) {
                header
                problem
                cutoff
                numpad
                footer
            }
            .padding(20)
        }
    }

    private var landscapeLayout: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(spacing: 18) {
                header
                problem
                cutoff
                footer
            }
            .frame(maxWidth: .infinity)

            numpad
                .frame(maxWidth: 340)
        }
        .padding(20)
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .center) {
            TimerRingView(timeLeft: vm.timeLeft, total: vm.totalDuration, label: vm.displayTime)

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                SectionLabel(text: "Score")
                AnimatedNumber(value: vm.correct)
                Text("\(vm.accuracyPercent)% accuracy")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
    }

    // MARK: Problem

    private var problem: some View {
        VStack(spacing: 12) {
            if let badge = headerBadge {
                Text(badge)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Theme.accentSoft, in: Capsule())
            }
            ProblemPromptView(
                prompt: vm.problem?.prompt ?? "",
                answer: vm.inputValue,
                flashCorrect: vm.flashCorrect
            )
            .shake(trigger: vm.shakeTrigger)
        }
    }

    // MARK: Cutoff

    @ViewBuilder
    private var cutoff: some View {
        if let progress = vm.cutoffProgress {
            CutoffBarView(
                progress: progress,
                secondsLabel: vm.questionTimeLeft.map { String(format: "%.1fs", $0) }
            )
        }
    }

    // MARK: Numpad

    private var numpad: some View {
        NumpadView(
            allowDecimal: vm.allowDecimal,
            allowNegative: vm.allowNegative,
            onDigit: { vm.appendDigit($0) },
            onDecimal: { vm.appendDecimal() },
            onToggleNegative: { vm.toggleNegative() },
            onBackspace: { vm.backspace() },
            onClear: { vm.clear() }
        )
    }

    // MARK: Footer

    @ViewBuilder
    private var footer: some View {
        if let subtitle {
            Text(subtitle)
                .font(.footnote)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity)
        }
    }

    // MARK: Hardware keyboard

    /// Captures hardware-keyboard input on iPad/Mac without showing a software
    /// keyboard. Mirrors the desktop physical-keyboard handling in the web app.
    private func handleKeyPress(_ press: KeyPress) -> KeyPress.Result {
        if press.key == .return {
            vm.submit()
            return .handled
        }
        if press.key == .delete {
            vm.backspace()
            return .handled
        }
        guard let character = press.characters.first else { return .ignored }
        if character.isNumber {
            vm.appendDigit(String(character))
            return .handled
        }
        if character == "." {
            vm.appendDecimal()
            return .handled
        }
        if character == "-" {
            vm.toggleNegative()
            return .handled
        }
        return .ignored
    }
}
