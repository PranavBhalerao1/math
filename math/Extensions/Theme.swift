//
//  Theme.swift
//  math
//
//  Centralised palette. Ports the CSS custom properties from `app/globals.css`
//  (emerald accent on a deep slate background) into adaptive SwiftUI colors so
//  the app reads well in both light and dark mode. The web app is dark-only;
//  the light variants are a native enhancement.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Theme

enum Theme {

    #if canImport(UIKit)
    /// Builds a color that adapts to the active interface style.
    private static func adaptive(dark: UIColor, light: UIColor) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        })
    }
    #else
    private static func adaptive(dark: UIColor, light: UIColor) -> Color { Color.black }
    #endif

    // MARK: Backgrounds

    /// App shell background (`--background` / `.app-shell` gradient base).
    static let background = adaptive(
        dark: UIColor(red: 0.004, green: 0.024, blue: 0.090, alpha: 1),   // #020617
        light: UIColor(red: 0.96, green: 0.97, blue: 0.99, alpha: 1)
    )

    /// Secondary background used for the gradient mid-stop.
    static let backgroundElevated = adaptive(
        dark: UIColor(red: 0.043, green: 0.071, blue: 0.125, alpha: 1),   // #0b1220
        light: UIColor(red: 0.92, green: 0.94, blue: 0.97, alpha: 1)
    )

    // MARK: Panels (translucent cards)

    /// `.app-panel` — subtle translucent surface.
    static let panel = adaptive(
        dark: UIColor(white: 1, alpha: 0.06),
        light: UIColor(white: 1, alpha: 0.75)
    )

    /// `.app-panel-strong` — stronger translucent surface.
    static let panelStrong = adaptive(
        dark: UIColor(white: 1, alpha: 0.10),
        light: UIColor(white: 1, alpha: 0.92)
    )

    /// `--border`.
    static let border = adaptive(
        dark: UIColor(white: 1, alpha: 0.14),
        light: UIColor(white: 0, alpha: 0.10)
    )

    // MARK: Text

    /// `--foreground`.
    static let foreground = adaptive(
        dark: UIColor(red: 0.945, green: 0.961, blue: 0.976, alpha: 1),   // #f1f5f9
        light: UIColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 1)
    )

    /// `--muted`.
    static let muted = adaptive(
        dark: UIColor(red: 0.639, green: 0.702, blue: 0.788, alpha: 1),   // #a3b3c9
        light: UIColor(red: 0.38, green: 0.43, blue: 0.52, alpha: 1)
    )

    // MARK: Accent (emerald)

    /// `--accent` #22c55e.
    static let accent = Color(red: 0.133, green: 0.773, blue: 0.369)

    /// `--accent-strong` #4ade80.
    static let accentStrong = Color(red: 0.290, green: 0.871, blue: 0.502)

    /// `--accent-soft` rgba(34,197,94,0.12).
    static let accentSoft = Color(red: 0.133, green: 0.773, blue: 0.369).opacity(0.12)

    /// Text color on top of the accent (matches `.app-button-primary` `#02140a`).
    static let onAccent = Color(red: 0.008, green: 0.078, blue: 0.039)

    // MARK: Feedback

    static let correct = accentStrong
    static let wrong = Color(red: 0.984, green: 0.443, blue: 0.443)   // rose-400
    static let warning = Color(red: 0.984, green: 0.749, blue: 0.141) // amber-400

    // MARK: Operation accent colors (dashboard cards)

    static func opColor(_ op: MilestoneOp) -> Color {
        switch op {
        case .add: return accent
        case .sub: return Color(red: 0.49, green: 0.83, blue: 0.99)   // sky
        case .mult: return Color(red: 0.66, green: 0.55, blue: 0.98)  // violet
        case .div: return Color(red: 0.98, green: 0.75, blue: 0.14)   // amber
        case .optiver: return Color(red: 0.98, green: 0.62, blue: 0.18) // orange
        }
    }
}

// MARK: - Background Gradient

/// The app shell gradient used behind every screen.
struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Theme.background, Theme.backgroundElevated, Theme.background],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}
