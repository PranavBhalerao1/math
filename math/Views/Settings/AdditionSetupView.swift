//
//  AdditionSetupView.swift
//  math
//
//  Addition practice setup. Ports the configuration surface of
//  `AdditionPracticePageClient.tsx`: six modes, per-mode numeric config, the
//  mixed subtype toggles, cutoff, duration, and a live estimated-pool preview.
//

import SwiftUI

// MARK: - Addition Setup

struct AdditionSetupView: View {
    @State private var vm = AdditionPracticeViewModel()
    @State private var started = false

    /// Mirrors `MODE_OPTIONS`.
    private let modeOptions: [(mode: AdditionMode, title: String, description: String)] = [
        (.facts, "Addition Facts", "Core single-digit fluency on high-frequency sums."),
        (.make10, "Make 10", "Complements to 10 for instant mental anchors."),
        (.near10, "Near 10", "Focused reps on 8s and 9s to reduce hesitation."),
        (.oneDigitPlusTwoDigit, "1-digit + 2-digit", "Bridge facts into practical mental addition."),
        (.twoDigitPlusTwoDigit, "2-digit + 2-digit", "Timed two-digit sums with optional carry bias."),
        (.mixed, "Mixed Addition", "Balanced blend of selected addition categories.")
    ]

    var body: some View {
        Group {
            if started {
                DrillSessionView(
                    title: "Addition",
                    subtitle: vm.mode.label,
                    op: MilestoneOp.add.rawValue,
                    drillMode: .addition,
                    makeDrill: { vm.makeDrill() },
                    onExit: { started = false }
                )
            } else {
                setup
            }
        }
    }

    // MARK: Setup

    private var setup: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    modeSection
                    configSection
                    SettingsCard { CutoffPickerView(enabled: bindable.cutoffEnabled, seconds: bindable.cutoffSeconds, presets: vm.cutoffPresets) }
                    SettingsCard { DurationPickerView(choice: bindable.durationChoice, customSeconds: bindable.customDuration, presets: vm.durationPresets) }
                    previewAndStart
                }
                .padding(20)
            }
        }
        .navigationTitle("Addition")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var bindable: Bindable<AdditionPracticeViewModel> { Bindable(vm) }

    // MARK: Mode

    private var modeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Mode")
            ForEach(modeOptions, id: \.mode) { option in
                ModeCard(title: option.title, subtitle: option.description, selected: vm.mode == option.mode) {
                    vm.mode = option.mode
                }
            }
        }
    }

    // MARK: Per-mode config

    @ViewBuilder
    private var configSection: some View {
        switch vm.mode {
        case .facts:
            SettingsCard {
                VStack(spacing: 12) {
                    LabeledStepper(label: "Min addend", value: bindable.factsMin, range: 0...20)
                    LabeledStepper(label: "Max addend", value: bindable.factsMax, range: 0...20)
                    Toggle("Exclude 0 and 1", isOn: bindable.excludeZeroOne).tint(Theme.accent).foregroundStyle(Theme.foreground)
                    Toggle("Exclude doubles", isOn: bindable.excludeDoubles).tint(Theme.accent).foregroundStyle(Theme.foreground)
                }
            }
        case .oneDigitPlusTwoDigit:
            SettingsCard {
                VStack(spacing: 12) {
                    LabeledStepper(label: "1-digit min", value: bindable.oneDigitMin, range: 1...9)
                    LabeledStepper(label: "1-digit max", value: bindable.oneDigitMax, range: 1...9)
                    LabeledStepper(label: "2-digit min", value: bindable.twoDigitMin, range: 10...99)
                    LabeledStepper(label: "2-digit max", value: bindable.twoDigitMax, range: 10...99)
                }
            }
        case .twoDigitPlusTwoDigit:
            SettingsCard {
                VStack(spacing: 12) {
                    LabeledStepper(label: "Addend min", value: bindable.twoPlusTwoMin, range: 10...99)
                    LabeledStepper(label: "Addend max", value: bindable.twoPlusTwoMax, range: 10...99)
                    Toggle("Favor carrying", isOn: bindable.favorCarrying).tint(Theme.accent).foregroundStyle(Theme.foreground)
                }
            }
        case .mixed:
            SettingsCard {
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel(text: "Active subtypes")
                    ForEach(AdditionGenerator.mixedSubtypes, id: \.self) { subtype in
                        Toggle(subtype.label, isOn: subtypeBinding(subtype))
                            .tint(Theme.accent).foregroundStyle(Theme.foreground)
                    }
                }
            }
        case .make10, .near10:
            EmptyView()
        }
    }

    private func subtypeBinding(_ subtype: AdditionSubtype) -> Binding<Bool> {
        Binding(
            get: { vm.mixedEnabled.contains(subtype) },
            set: { isOn in
                if isOn { vm.mixedEnabled.insert(subtype) } else { vm.mixedEnabled.remove(subtype) }
            }
        )
    }

    // MARK: Preview + Start

    private var previewAndStart: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Estimated pool")
                    .font(.footnote).foregroundStyle(Theme.muted)
                Spacer()
                Text("\(vm.estimatedPool) problems")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.foreground)
            }
            Button("Start Practice") { started = true }
                .buttonStyle(PrimaryButtonStyle(fullWidth: true))
                .disabled(!vm.canStart)
                .opacity(vm.canStart ? 1 : 0.5)
        }
        .padding(18)
        .panelStrong()
    }
}

// MARK: - Settings Card

/// A panel wrapper for a setup section.
struct SettingsCard<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .panel()
    }
}
