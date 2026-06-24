//
//  SubtractionSetupView.swift
//  math
//
//  Subtraction practice setup. Mirrors the subtraction client's surface:
//  mode selection, cutoff, and duration.
//

import SwiftUI

// MARK: - Subtraction Setup

struct SubtractionSetupView: View {
    @State private var vm = SubtractionPracticeViewModel()
    @State private var started = false

    private let modeOptions: [(mode: SubtractionMode, title: String, description: String)] = [
        (.facts, "Subtraction Facts", "Single-digit subtraction fluency."),
        (.bridge10, "Bridge Through 10", "Step across ten on teen-minus-digit problems."),
        (.twoMinusOne, "2-digit − 1-digit", "Two-digit numbers minus a single digit, borrow-biased."),
        (.twoMinusTwo, "2-digit − 2-digit", "Clean two-digit mental subtraction."),
        (.mixed, "Mixed Fundamentals", "A blend of all subtraction subtypes.")
    ]

    var body: some View {
        Group {
            if started {
                DrillSessionView(
                    title: "Subtraction",
                    subtitle: vm.mode.label,
                    op: MilestoneOp.sub.rawValue,
                    drillMode: .subtraction,
                    makeDrill: { vm.makeDrill() },
                    onExit: { started = false }
                )
            } else {
                setup
            }
        }
    }

    private var bindable: Bindable<SubtractionPracticeViewModel> { Bindable(vm) }

    private var setup: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(text: "Mode")
                        ForEach(modeOptions, id: \.mode) { option in
                            ModeCard(title: option.title, subtitle: option.description, selected: vm.mode == option.mode) {
                                vm.mode = option.mode
                            }
                        }
                    }
                    SettingsCard { CutoffPickerView(enabled: bindable.cutoffEnabled, seconds: bindable.cutoffSeconds, presets: vm.cutoffPresets) }
                    SettingsCard { DurationPickerView(choice: bindable.durationChoice, customSeconds: bindable.customDuration, presets: vm.durationPresets) }
                    Button("Start Practice") { started = true }
                        .buttonStyle(PrimaryButtonStyle(fullWidth: true))
                }
                .padding(20)
            }
        }
        .navigationTitle("Subtraction")
        .navigationBarTitleDisplayMode(.inline)
    }
}
