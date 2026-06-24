//
//  SettingsView.swift
//  math
//
//  User preferences. The web app had no settings page (FEATURE_SUMMARY §7 —
//  "No persistent settings"); this is a native enhancement persisting feedback
//  and default-duration preferences via `AppState` (`UserDefaults`-backed).
//

import SwiftUI

// MARK: - Settings View

struct SettingsView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var state = appState

        ZStack {
            AppBackground()
            Form {
                Section {
                    Toggle("Haptic feedback", isOn: $state.hapticsEnabled)
                    Toggle("Sound effects", isOn: $state.soundEnabled)
                    Toggle("Auto-advance on correct", isOn: $state.autoAdvanceEnabled)
                } header: {
                    Text("Feedback")
                } footer: {
                    Text("Sound respects the silent switch. Auto-advance moves to the next question the moment your answer is correct.")
                }

                Section("Defaults") {
                    Stepper(value: $state.defaultDurationSeconds, in: 30...600, step: 30) {
                        HStack {
                            Text("Default duration")
                            Spacer()
                            Text("\(state.defaultDurationSeconds)s").foregroundStyle(Theme.muted).monospacedDigit()
                        }
                    }
                }

                Section("About") {
                    LabeledContent("App", value: "math")
                    LabeledContent("Mode", value: "Native iOS · SwiftUI")
                    Text("Mental-math training for quant interviews. Race the clock across addition, subtraction, multiplication, division, and the Optiver 80-in-8 benchmark.")
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                }
            }
            .scrollContentBackground(.hidden)
            .tint(Theme.accent)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}
