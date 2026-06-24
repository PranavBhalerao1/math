//
//  NumpadView.swift
//  math
//
//  Custom SwiftUI numpad — the native replacement for the system keyboard,
//  porting the 3×3 grid layout and key affordances of
//  `components/NumericAnswerPad.tsx`. Digits append, ⌫ deletes, and optional
//  decimal / ± keys appear based on the active drill.
//

import SwiftUI

// MARK: - Key Style

/// Press affordance for numpad keys (`active:scale-[0.97]` + emerald flash).
struct NumpadKeyStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(configuration.isPressed ? Theme.accentSoft : Theme.panel,
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(configuration.isPressed ? Theme.accent.opacity(0.7) : Theme.border, lineWidth: 1)
            )
            .foregroundStyle(configuration.isPressed ? Theme.accentStrong : Theme.foreground)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

// MARK: - Numpad View

struct NumpadView: View {
    let allowDecimal: Bool
    let allowNegative: Bool
    let onDigit: (String) -> Void
    let onDecimal: () -> Void
    let onToggleNegative: () -> Void
    let onBackspace: () -> Void
    let onClear: () -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        VStack(spacing: 12) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(1...9, id: \.self) { digit in
                    digitKey("\(digit)")
                }
                bottomLeftKey
                digitKey("0")
                backspaceKey
            }

            if allowNegative {
                Button(action: onToggleNegative) {
                    Text("±").font(.title3.weight(.semibold)).frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(NumpadKeyStyle())
                .accessibilityLabel("Toggle negative")
            }
        }
        .padding(16)
        .background(Theme.background.opacity(0.25), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Theme.border, lineWidth: 1))
    }

    // MARK: Keys

    private func digitKey(_ digit: String) -> some View {
        Button {
            onDigit(digit)
        } label: {
            Text(digit).font(.title2.weight(.semibold))
        }
        .buttonStyle(NumpadKeyStyle())
        .accessibilityLabel(digit)
    }

    /// The web pad shows a decimal key when allowed, otherwise a Clear key.
    @ViewBuilder
    private var bottomLeftKey: some View {
        if allowDecimal {
            Button(action: onDecimal) {
                Text(".").font(.title2.weight(.semibold))
            }
            .buttonStyle(NumpadKeyStyle())
            .accessibilityLabel("Decimal point")
        } else {
            Button(action: onClear) {
                Text("Clear")
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .tracking(1.2)
            }
            .buttonStyle(NumpadKeyStyle())
            .accessibilityLabel("Clear")
        }
    }

    private var backspaceKey: some View {
        Button(action: onBackspace) {
            Image(systemName: "delete.left").font(.title3.weight(.semibold))
        }
        .buttonStyle(NumpadKeyStyle())
        .accessibilityLabel("Backspace")
    }
}
