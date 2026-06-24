//
//  CutoffBarView.swift
//  math
//
//  Thin per-question cutoff progress bar that shrinks to zero over the cutoff
//  budget. Ports the `cutoffProgress` bar in `DrillEngine.tsx`.
//

import SwiftUI

// MARK: - Cutoff Bar

struct CutoffBarView: View {
    /// Remaining fraction `0...1`.
    let progress: Double
    /// Remaining seconds label (e.g. "1.4s").
    let secondsLabel: String?

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.border)
                    Capsule()
                        .fill(progress <= 0.25 ? Theme.wrong : Theme.foreground)
                        .frame(width: max(0, geo.size.width * progress))
                        .animation(.linear(duration: 0.1), value: progress)
                }
            }
            .frame(height: 6)

            if let secondsLabel {
                Text(secondsLabel)
                    .font(.footnote.monospaced())
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
