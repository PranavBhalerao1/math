//
//  MultiplicationSetupView.swift
//  math
//
//  Multiplication practice setup. Ports `MultiplicationPracticePageClient.tsx`:
//  a 1–20 table selection grid, a multiplier range, cutoff, and duration.
//

import SwiftUI

// MARK: - Multiplication Setup

struct MultiplicationSetupView: View {
    @State private var vm = MultiplicationPracticeViewModel()
    @State private var started = false

    private let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 5)

    var body: some View {
        Group {
            if started {
                DrillSessionView(
                    title: "Multiplication",
                    subtitle: "Tables: \(vm.sortedTables.map(String.init).joined(separator: ", "))",
                    op: MilestoneOp.mult.rawValue,
                    drillMode: .timesTables,
                    makeDrill: { vm.makeDrill() },
                    onExit: { started = false }
                )
            } else {
                setup
            }
        }
    }

    private var bindable: Bindable<MultiplicationPracticeViewModel> { Bindable(vm) }

    private var setup: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    tableSection
                    multiplierSection
                    SettingsCard { CutoffPickerView(enabled: bindable.cutoffEnabled, seconds: bindable.cutoffSeconds, presets: vm.cutoffPresets) }
                    SettingsCard { DurationPickerView(choice: bindable.durationChoice, customSeconds: bindable.customDuration, presets: vm.durationPresets) }
                    startSection
                }
                .padding(20)
            }
        }
        .navigationTitle("Multiplication")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var tableSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Times tables")
            LazyVGrid(columns: gridColumns, spacing: 8) {
                ForEach(vm.allTables, id: \.self) { table in
                    let selected = vm.selectedTables.contains(table)
                    Button("\(table)") { vm.toggleTable(table) }
                        .buttonStyle(PillButtonStyle(selected: selected))
                }
            }
        }
        .padding(18)
        .panel()
    }

    private var multiplierSection: some View {
        SettingsCard {
            VStack(spacing: 12) {
                LabeledStepper(label: "Multiplier min", value: bindable.multMin, range: 1...20)
                LabeledStepper(label: "Multiplier max", value: bindable.multMax, range: 1...20)
            }
        }
    }

    private var startSection: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Total facts").font(.footnote).foregroundStyle(Theme.muted)
                Spacer()
                Text("\(vm.totalFacts)").font(.subheadline.weight(.semibold)).foregroundStyle(Theme.foreground)
            }
            Button("Start Practice") { started = true }
                .buttonStyle(PrimaryButtonStyle(fullWidth: true))
                .disabled(!vm.canStart)
                .opacity(vm.canStart ? 1 : 0.5)
            if !vm.canStart {
                Text("Select at least one table to begin.")
                    .font(.caption).foregroundStyle(Theme.muted)
            }
        }
        .padding(18)
        .panelStrong()
    }
}
