//
//  PanelModifiers.swift
//  math
//
//  Reusable surface styling that ports `.app-panel` / `.app-panel-strong` from
//  `app/globals.css`: translucent fill, hairline border, rounded corners, soft
//  shadow.
//

import SwiftUI

// MARK: - Panel Modifier

private struct PanelModifier: ViewModifier {
    var strong: Bool
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(strong ? Theme.panelStrong : Theme.panel, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Theme.border, lineWidth: 1)
            )
            .shadow(color: .black.opacity(strong ? 0.32 : 0.25), radius: 18, x: 0, y: 12)
    }
}

extension View {
    /// Equivalent to `.app-panel`.
    func panel(cornerRadius: CGFloat = 24) -> some View {
        modifier(PanelModifier(strong: false, cornerRadius: cornerRadius))
    }

    /// Equivalent to `.app-panel-strong`.
    func panelStrong(cornerRadius: CGFloat = 24) -> some View {
        modifier(PanelModifier(strong: true, cornerRadius: cornerRadius))
    }
}

// MARK: - Section Label

/// The recurring uppercase tracked label (e.g. "TIME", "SCORE").
struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.caption2.weight(.semibold))
            .tracking(2.4)
            .foregroundStyle(Theme.muted)
    }
}
