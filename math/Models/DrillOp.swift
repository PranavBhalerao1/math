//
//  DrillOp.swift
//  math
//
//  Core operation + mode enumerations ported 1:1 from the web app's
//  `types/index.ts` and the various practice generators.
//

import Foundation

// MARK: - Drill Operation

/// The four arithmetic operations a drill can target.
/// Mirrors `DrillOp` in `types/index.ts`.
enum DrillOp: String, CaseIterable, Codable, Identifiable, Hashable {
    case mult
    case add
    case sub
    case div

    var id: String { rawValue }

    /// Human label used throughout the UI.
    var label: String {
        switch self {
        case .add: return "Addition"
        case .sub: return "Subtraction"
        case .mult: return "Multiplication"
        case .div: return "Division"
        }
    }

    /// The infix symbol used when rendering a prompt for this operation.
    var symbol: String {
        switch self {
        case .add: return "+"
        case .sub: return "−"
        case .mult: return "×"
        case .div: return "/"
        }
    }
}

// MARK: - Drill Mode

/// Top level drill mode. Mirrors `DrillMode` in `types/index.ts`.
/// (`mixed` is a native addition so the mixed drill persists distinctly.)
enum DrillMode: String, Codable, Hashable {
    case optiver
    case timesTables = "times-tables"
    case addition
    case subtraction
    case division
    case mixed
}

// MARK: - Milestone Operation

/// Operations represented in the milestone catalogue (adds `optiver`).
/// Mirrors `MilestoneOp` in `lib/milestones.ts`.
enum MilestoneOp: String, CaseIterable, Codable, Identifiable, Hashable {
    case add
    case sub
    case mult
    case div
    case optiver

    var id: String { rawValue }

    /// Mirrors `OP_LABELS` in `lib/milestones.ts`.
    var label: String {
        switch self {
        case .add: return "Addition"
        case .sub: return "Subtraction"
        case .mult: return "Multiplication"
        case .div: return "Division"
        case .optiver: return "Optiver"
        }
    }
}
