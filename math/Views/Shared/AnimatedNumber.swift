//
//  AnimatedNumber.swift
//  math
//
//  Animated numeric displays. `AnimatedNumber` uses the system numeric content
//  transition for live score changes (the rolling-odometer effect). `CountUpNumber`
//  ramps from zero to a target on appear for the results screen.
//

import SwiftUI

// MARK: - Live Animated Number

/// A number that animates between values using `.numericText` whenever it changes.
struct AnimatedNumber: View {
    let value: Int
    var font: Font = .system(size: 34, weight: .semibold, design: .rounded)
    var color: Color = Theme.accent

    var body: some View {
        Text("\(value)")
            .font(font)
            .monospacedDigit()
            .foregroundStyle(color)
            .contentTransition(.numericText(value: Double(value)))
            .animation(.snappy(duration: 0.35), value: value)
    }
}

// MARK: - Count-Up Number

/// Ramps from 0 to `target` over `duration` on appear. Used on the results
/// screen so each stat visibly counts up.
struct CountUpNumber: View {
    let target: Int
    var duration: Double = 0.8
    var suffix: String = ""
    var font: Font = .system(size: 22, weight: .semibold, design: .rounded)
    var color: Color = Theme.foreground

    @State private var current = 0

    var body: some View {
        Text("\(current)\(suffix)")
            .font(font)
            .monospacedDigit()
            .foregroundStyle(color)
            .task(id: target) {
                await rampUp()
            }
    }

    /// Steps the displayed value toward the target on the main actor.
    private func rampUp() async {
        guard target > 0 else { current = 0; return }
        current = 0
        let steps = min(target, 40)
        let stepDelay = UInt64((duration / Double(steps)) * 1_000_000_000)
        for step in 1...steps {
            let value = Int((Double(step) / Double(steps) * Double(target)).rounded())
            withAnimation(.easeOut(duration: 0.1)) { current = value }
            try? await Task.sleep(nanoseconds: stepDelay)
            if Task.isCancelled { current = target; return }
        }
        current = target
    }
}
