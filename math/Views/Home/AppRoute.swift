//
//  AppRoute.swift
//  math
//
//  Value-based navigation routes for the `NavigationStack`. Mirrors the web
//  app's route map (dashboard → practice/drill/optiver/learn/progress/stats).
//

import Foundation

// MARK: - App Route

enum AppRoute: Hashable {
    case practiceMenu
    case addition
    case subtraction
    case multiplication
    case division
    case mixedDrill
    case optiver
    case progress
    case progressDetail(MilestoneOp)
    case stats
    case settings
    case learn
    case learnPost(String)
    case learnCategory(MilestoneOp)
}
