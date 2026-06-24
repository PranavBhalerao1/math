//
//  RootView.swift
//  math
//
//  The navigation host. A single `NavigationStack` rooted at the dashboard
//  resolves every `AppRoute`, mirroring the web app's route tree. A toolbar
//  Settings button is always reachable.
//

import SwiftUI

// MARK: - Root View

struct RootView: View {
    var body: some View {
        NavigationStack {
            HomeView()
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        NavigationLink(value: AppRoute.settings) {
                            Image(systemName: "gearshape")
                        }
                    }
                }
                .navigationDestination(for: AppRoute.self, destination: destination)
        }
        .tint(Theme.accent)
    }

    // MARK: Destinations

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .practiceMenu:
            PracticeMenuView()
        case .addition:
            AdditionSetupView()
        case .subtraction:
            SubtractionSetupView()
        case .multiplication:
            MultiplicationSetupView()
        case .division:
            DivisionSetupView()
        case .mixedDrill:
            MixedDrillSetupView()
        case .optiver:
            OptiverQuizView()
        case .progress:
            MilestoneProgressView()
        case let .progressDetail(op):
            MilestoneDetailView(op: op)
        case .stats:
            StatsView()
        case .settings:
            SettingsView()
        case .learn:
            LearnView()
        case let .learnPost(slug):
            LearnDetailView(slug: slug)
        case let .learnCategory(op):
            MilestoneDetailView(op: op)
        }
    }
}
