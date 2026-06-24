//
//  MathApp.swift
//  math
//
//  App entry point. Wires the SwiftData `ModelContainer` (sessions + milestone
//  completions) and injects the shared `AppState` into the environment, then
//  presents the navigation root in a preferred dark appearance.
//

import SwiftUI
import SwiftData

// MARK: - App

@main
struct MathApp: App {

    /// Shared app-wide state (preferences + persistence helpers).
    @State private var appState = AppState()

    /// SwiftData container for all persistent models.
    private let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: SessionRecord.self, MilestoneCompletion.self)
        } catch {
            // A failed store is unrecoverable at launch; fall back to in-memory
            // so the app still runs (sessions just won't persist this launch).
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            // Force-unwrap avoided: an in-memory container creation is reliable,
            // but we still guard it to satisfy the no-crash policy.
            if let fallback = try? ModelContainer(for: SessionRecord.self, MilestoneCompletion.self, configurations: config) {
                container = fallback
            } else {
                fatalError("Unable to create a SwiftData container: \(error.localizedDescription)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .tint(Theme.accent)
        }
        .modelContainer(container)
    }
}
