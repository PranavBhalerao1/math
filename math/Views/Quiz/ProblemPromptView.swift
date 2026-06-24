//
//  ProblemPromptView.swift
//  math
//
//  The large problem display with the emerald correct-flash (`flashVisible` in
//  `DrillEngine.tsx`) and a spring-in checkmark overlay, plus the current
//  answer beneath. Combines the green flash + checkmark requested for correct
//  answers.
//

import SwiftUI

// MARK: - Problem Prompt

struct ProblemPromptView: View {
    let prompt: String
    let answer: String
    let flashCorrect: Bool

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Text(prompt)
                    .font(.system(size: 48, weight: .semibold, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .foregroundStyle(Theme.foreground)
                    .id(prompt) // re-identify so transitions fire per problem
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.94)),
                        removal: .opacity
                    ))

                if flashCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(Theme.accentStrong)
                        .transition(.scale(scale: 0.4).combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 44)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(flashCorrect ? Theme.accentSoft : Theme.background.opacity(0.2))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(flashCorrect ? Theme.accent.opacity(0.6) : Theme.border, lineWidth: 1)
            )
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: flashCorrect)
            .animation(.snappy(duration: 0.25), value: prompt)

            AnswerDisplay(answer: answer)
        }
    }
}

// MARK: - Answer Display

/// Read-only display of the in-progress answer (no system keyboard).
private struct AnswerDisplay: View {
    let answer: String

    var body: some View {
        HStack {
            Text(answer.isEmpty ? "Type your answer" : answer)
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .foregroundStyle(answer.isEmpty ? Theme.muted.opacity(0.7) : Theme.foreground)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Spacer()
            // Blinking caret to signal the active input field.
            BlinkingCaret()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.background.opacity(0.25), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.border, lineWidth: 1))
        .accessibilityLabel("Answer: \(answer.isEmpty ? "empty" : answer)")
    }
}

// MARK: - Caret

private struct BlinkingCaret: View {
    @State private var visible = true
    var body: some View {
        RoundedRectangle(cornerRadius: 1)
            .fill(Theme.accent)
            .frame(width: 2, height: 26)
            .opacity(visible ? 1 : 0)
            .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: visible)
            .onAppear { visible = false }
    }
}
