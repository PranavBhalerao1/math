//
//  TimerRingView.swift
//  math
//
//  Animated circular progress ring (`Circle` + `.trim` with a linear
//  animation), as requested. Shows the remaining session time as both a ring
//  and an MM:SS label, turning amber/red as time runs low.
//

import SwiftUI

// MARK: - Timer Ring

struct TimerRingView: View {
    /// Remaining seconds.
    let timeLeft: Int
    /// Total session seconds (for the fill fraction).
    let total: Int
    let label: String

    private var fraction: Double {
        guard total > 0 else { return 0 }
        return max(0, min(1, Double(timeLeft) / Double(total)))
    }

    /// Urgency color shift as time runs out.
    private var ringColor: Color {
        if timeLeft <= 5 { return Theme.wrong }
        if timeLeft <= 15 { return Theme.warning }
        return Theme.accent
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.border, lineWidth: 8)

            Circle()
                .trim(from: 0, to: fraction)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: fraction)

            VStack(spacing: 2) {
                Text(label)
                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Theme.foreground)
                    .contentTransition(.numericText())
                    .animation(.snappy, value: timeLeft)
                Text("remaining")
                    .font(.caption2)
                    .foregroundStyle(Theme.muted)
            }
        }
        .frame(width: 116, height: 116)
        .accessibilityLabel("Time remaining \(label)")
    }
}
