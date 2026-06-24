//
//  MixedDrillViewModel.swift
//  math
//
//  Setup + session orchestration for the mixed drill. Ports
//  `DrillPageClient.tsx`: toggle any combination of operations, edit each
//  operation's `[a, b]` ranges, and pick a duration. One operation runs a
//  single-op milestone drill; multiple run the mixed generator.
//

import Foundation
import Observation

// MARK: - Range Config

/// Editable `[aMin...aMax] x [bMin...bMax]` for one operation.
struct RangeConfig: Hashable {
    var aMin: Int
    var aMax: Int
    var bMin: Int
    var bMax: Int
}

// MARK: - Mixed Drill View Model

@Observable
@MainActor
final class MixedDrillViewModel {

    // MARK: Config

    /// Which operations are enabled. Defaults to addition only (mirrors the web default).
    var activeOps: Set<DrillOp> = [.add]

    /// Per-operation ranges. Defaults mirror `DEFAULT_RAW_CONFIG`.
    var ranges: [DrillOp: RangeConfig] = [
        .add: RangeConfig(aMin: 2, aMax: 999, bMin: 2, bMax: 999),
        .sub: RangeConfig(aMin: 2, aMax: 999, bMin: 2, bMax: 999),
        .mult: RangeConfig(aMin: 2, aMax: 99, bMin: 2, bMax: 99),
        .div: RangeConfig(aMin: 2, aMax: 99, bMin: 2, bMax: 99)
    ]

    var durationChoice: DurationChoice = .preset(120)
    var customDuration = 120

    /// Duration presets. Mirrors `DURATION_OPTIONS` (2/4/8 min).
    let durationPresets: [(label: String, seconds: Int)] = [
        ("2 min", 120), ("4 min", 240), ("8 min", 480)
    ]

    /// Stable display order. Mirrors `OP_OPTIONS`.
    let opOrder: [DrillOp] = [.add, .sub, .mult, .div]

    // MARK: Derived

    var effectiveDuration: Int {
        switch durationChoice {
        case let .preset(seconds): return seconds
        case .custom: return max(10, customDuration)
        }
    }

    /// Selected operations in display order. Mirrors `selectedOps`.
    var selectedOps: [DrillOp] { opOrder.filter { activeOps.contains($0) } }

    var primaryOp: DrillOp { selectedOps.first ?? .add }

    var canStart: Bool { !selectedOps.isEmpty }

    func toggleOp(_ op: DrillOp) {
        if activeOps.contains(op) { activeOps.remove(op) } else { activeOps.insert(op) }
    }

    func config(for op: DrillOp) -> RangeConfig {
        ranges[op] ?? RangeConfig(aMin: 1, aMax: 1, bMin: 1, bMax: 1)
    }

    /// Mirrors `clampRange`.
    private func clamp(_ config: RangeConfig) -> RangeConfig {
        RangeConfig(
            aMin: max(1, min(config.aMin, config.aMax)),
            aMax: max(1, max(config.aMin, config.aMax)),
            bMin: max(1, min(config.bMin, config.bMax)),
            bMax: max(1, max(config.bMin, config.bMax))
        )
    }

    private func normalized(_ op: DrillOp) -> RangeConfig { clamp(config(for: op)) }

    /// Mirrors `mixedConfig`.
    private var mixedConfig: MixedProblemConfig {
        var dict: [DrillOp: (a: ClosedRange<Int>, b: ClosedRange<Int>)] = [:]
        for op in opOrder {
            let c = normalized(op)
            dict[op] = (c.aMin...c.aMax, c.bMin...c.bMax)
        }
        return MixedProblemConfig(ranges: dict)
    }

    /// Mirrors `configuredMilestone` for the single-op case.
    private var configuredMilestone: DrillMilestone {
        let c = normalized(primaryOp)
        return DrillMilestone(
            id: "custom-\(selectedOps.map(\.rawValue).joined(separator: "-"))-\(c.aMin)-\(c.aMax)-\(c.bMin)-\(c.bMax)",
            op: primaryOp,
            label: "Custom Drill",
            aRange: c.aMin...c.aMax,
            bRange: c.bMin...c.bMax
        )
    }

    /// Human summary of selected operations for the preview panel.
    var selectedOpsLabel: String {
        selectedOps.isEmpty ? "None selected" : selectedOps.map(\.label).joined(separator: ", ")
    }

    var modeLabel: String {
        selectedOps.count > 1 ? "Mixed drill" : primaryOp.label
    }

    // MARK: Drill construction

    func makeDrill() -> DrillViewModel {
        let ops = selectedOps
        let mixedConfig = self.mixedConfig
        let milestone = configuredMilestone
        let isMixed = ops.count > 1

        let config = DrillConfig(
            durationSeconds: effectiveDuration,
            questionCutoffSeconds: nil,
            allowDecimal: false,
            allowNegative: false,
            autoAdvance: true,
            provideProblem: { _ in
                if isMixed && !ops.isEmpty {
                    return ProblemGenerator.generateMixed(ops: ops, config: mixedConfig)
                }
                return ProblemGenerator.generate(for: milestone)
            }
        )
        return DrillViewModel(config: config)
    }
}
