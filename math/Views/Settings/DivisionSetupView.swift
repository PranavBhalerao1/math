//
//  DivisionSetupView.swift
//  math
//
//  Division practice setup. Mirrors the division client: six modes plus cutoff
//  and duration. Division allows decimal answers (percent practice).
//

import SwiftUI

// MARK: - Division Setup

struct DivisionSetupView: View {
    @State private var vm = DivisionPracticeViewModel()
    @State private var started = false

    private let modeOptions: [(mode: DivisionMode, title: String, description: String)] = [
        (.facts, "Division Facts", "Exact division facts up to ÷12."),
        (.twoDigit, "2-digit / 1-digit", "Two-digit dividends with single-digit divisors."),
        (.threeDigit, "3-digit / 1-digit", "Three-digit clean divisions."),
        (.missingValue, "Missing Value", "Solve for the missing number in an equation."),
        (.percent, "Percent Practice", "Friendly percentages of round numbers."),
        (.mixed, "Mixed Speed Mode", "A blend of all division subtypes.")
    ]

    var body: some View {
        Group {
            if started {
                DrillSessionView(
                    title: "Division",
                    subtitle: vm.mode.label,
                    op: MilestoneOp.div.rawValue,
                    drillMode: .division,
                    makeDrill: { vm.makeDrill() },
                    onExit: { started = false }
                )
            } else {
                setup
            }
        }
    }

    private var bindable: Bindable<DivisionPracticeViewModel> { Bindable(vm) }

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
        .navigationTitle("Division")
        .navigationBarTitleDisplayMode(.inline)
    }
}
