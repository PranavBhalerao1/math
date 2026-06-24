//
//  MixedDrillSetupView.swift
//  math
//
//  Mixed drill setup. Ports `DrillPageClient.tsx`: toggle any combination of
//  operations, edit each operation's number ranges, pick a duration, and see a
//  live session preview. One op runs a single-op drill; multiple run mixed.
//

import SwiftUI

// MARK: - Mixed Drill Setup

struct MixedDrillSetupView: View {
    @State private var vm = MixedDrillViewModel()
    @State private var started = false

    private let helper: [DrillOp: String] = [
        .add: "Custom addition range",
        .sub: "Larger minus smaller",
        .mult: "Times tables or larger products",
        .div: "Clean integer answers"
    ]

    var body: some View {
        Group {
            if started {
                DrillSessionView(
                    title: "Drill",
                    subtitle: vm.selectedOpsLabel,
                    op: vm.selectedOps.count > 1 ? "mixed" : vm.primaryOp.rawValue,
                    drillMode: vm.selectedOps.count > 1 ? .mixed : drillMode(for: vm.primaryOp),
                    makeDrill: { vm.makeDrill() },
                    onExit: { started = false }
                )
            } else {
                setup
            }
        }
    }

    private func drillMode(for op: DrillOp) -> DrillMode {
        switch op {
        case .add: return .addition
        case .sub: return .subtraction
        case .div: return .division
        case .mult: return .timesTables
        }
    }

    private var setup: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    opSection
                    SettingsCard {
                        DurationPickerView(
                            choice: Bindable(vm).durationChoice,
                            customSeconds: Bindable(vm).customDuration,
                            presets: vm.durationPresets.map(\.seconds)
                        )
                    }
                    previewSection
                }
                .padding(20)
            }
        }
        .navigationTitle("Drill")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Operations

    private var opSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Operations")
            ForEach(vm.opOrder, id: \.self) { op in
                opCard(op)
            }
        }
    }

    private func opCard(_ op: DrillOp) -> some View {
        let enabled = vm.activeOps.contains(op)
        return VStack(alignment: .leading, spacing: 14) {
            Button { vm.toggleOp(op) } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(op.label).font(.headline).foregroundStyle(Theme.foreground)
                        Text(helper[op] ?? "").font(.footnote).foregroundStyle(Theme.muted)
                    }
                    Spacer()
                    Image(systemName: enabled ? "checkmark.square.fill" : "square")
                        .font(.title3)
                        .foregroundStyle(enabled ? Theme.accent : Theme.muted.opacity(0.5))
                }
            }
            .buttonStyle(.plain)

            if enabled {
                Divider().overlay(Theme.border)
                rangeEditors(for: op)
            }
        }
        .padding(16)
        .background(enabled ? Theme.accentSoft : Theme.panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(enabled ? Theme.accent.opacity(0.35) : Theme.border, lineWidth: 1))
    }

    private func rangeEditors(for op: DrillOp) -> some View {
        VStack(spacing: 10) {
            LabeledStepper(label: "First min", value: binding(op, \.aMin), range: 1...9999)
            LabeledStepper(label: "First max", value: binding(op, \.aMax), range: 1...9999)
            LabeledStepper(label: "Second min", value: binding(op, \.bMin), range: 1...9999)
            LabeledStepper(label: "Second max", value: binding(op, \.bMax), range: 1...9999)
        }
    }

    /// Builds a binding into one field of one operation's range config.
    private func binding(_ op: DrillOp, _ keyPath: WritableKeyPath<RangeConfig, Int>) -> Binding<Int> {
        Binding(
            get: { vm.config(for: op)[keyPath: keyPath] },
            set: { newValue in
                var config = vm.config(for: op)
                config[keyPath: keyPath] = newValue
                vm.ranges[op] = config
            }
        )
    }

    // MARK: Preview

    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Session preview")
            row("Operations", vm.selectedOpsLabel)
            row("Duration", durationLabel)
            row("Mode", vm.modeLabel)
            Button("Start drill") { started = true }
                .buttonStyle(PrimaryButtonStyle(fullWidth: true))
                .disabled(!vm.canStart)
                .opacity(vm.canStart ? 1 : 0.5)
                .padding(.top, 4)
        }
        .padding(18)
        .panelStrong()
    }

    private var durationLabel: String {
        let seconds = vm.effectiveDuration
        return seconds % 60 == 0 ? "\(seconds / 60) min" : "\(seconds)s"
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.footnote).foregroundStyle(Theme.muted)
            Spacer()
            Text(value).font(.subheadline.weight(.medium)).foregroundStyle(Theme.foreground)
        }
    }
}
