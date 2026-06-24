//
//  SetupControls.swift
//  math
//
//  Reusable setup widgets shared by every practice/drill setup screen:
//  selectable mode cards, the duration picker (presets + custom), the
//  per-question cutoff picker, and a labelled numeric stepper. Keeps the
//  individual setup screens small and consistent.
//

import SwiftUI

// MARK: - Mode Card

/// A tappable card representing one selectable option (drill mode / subtype).
struct ModeCard: View {
    let title: String
    let subtitle: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Theme.foreground)
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(selected ? Theme.accent : Theme.muted.opacity(0.5))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? Theme.accentSoft : Theme.panel,
                        in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(selected ? Theme.accent.opacity(0.4) : Theme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Duration Picker

struct DurationPickerView: View {
    @Binding var choice: DurationChoice
    @Binding var customSeconds: Int
    let presets: [Int]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Duration")
            FlowRow(spacing: 8) {
                ForEach(presets, id: \.self) { seconds in
                    Button(label(for: seconds)) {
                        choice = .preset(seconds)
                    }
                    .buttonStyle(PillButtonStyle(selected: choice == .preset(seconds)))
                }
                Button("Custom") {
                    choice = .custom
                }
                .buttonStyle(PillButtonStyle(selected: choice == .custom))
            }
            if choice == .custom {
                Stepper(value: $customSeconds, in: 10...1800, step: 10) {
                    Text("\(customSeconds)s")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.foreground)
                }
                .tint(Theme.accent)
            }
        }
    }

    private func label(for seconds: Int) -> String {
        seconds % 60 == 0 ? "\(seconds / 60) min" : "\(seconds)s"
    }
}

// MARK: - Cutoff Picker

struct CutoffPickerView: View {
    @Binding var enabled: Bool
    @Binding var seconds: Double
    let presets: [Double]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: $enabled) {
                Text("Per-question cutoff")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.foreground)
            }
            .tint(Theme.accent)

            if enabled {
                FlowRow(spacing: 8) {
                    ForEach(presets, id: \.self) { value in
                        Button(format(value)) {
                            seconds = value
                        }
                        .buttonStyle(PillButtonStyle(selected: abs(seconds - value) < 0.001))
                    }
                }
            }
        }
    }

    private func format(_ value: Double) -> String {
        value == value.rounded() ? "\(Int(value))s" : String(format: "%.1fs", value)
    }
}

// MARK: - Labelled Stepper

struct LabeledStepper: View {
    let label: String
    @Binding var value: Int
    var range: ClosedRange<Int> = 0...999

    var body: some View {
        Stepper(value: $value, in: range) {
            HStack {
                Text(label).font(.subheadline).foregroundStyle(Theme.muted)
                Spacer()
                Text("\(value)").font(.subheadline.weight(.semibold).monospacedDigit()).foregroundStyle(Theme.foreground)
            }
        }
        .tint(Theme.accent)
    }
}

// MARK: - Flow Row

/// A simple wrapping HStack used for pill rows (iOS 17 `Layout`).
struct FlowRow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[LayoutSubview]] = [[]]
        var x: CGFloat = 0
        var totalHeight: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, !(rows.last?.isEmpty ?? true) {
                rows.append([])
                totalHeight += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            rows[rows.count - 1].append(subview)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        totalHeight += rowHeight
        return CGSize(width: maxWidth == .infinity ? x : maxWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
