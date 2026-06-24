//
//  ActionCard.swift
//  math
//
//  The dashboard action tile. Ports the look of the web `ActionCard`: a
//  rounded, glowing surface with an icon badge, title, description, and CTA.
//

import SwiftUI

// MARK: - Action Card

struct ActionCard: View {
    let title: String
    let description: String
    let cta: String
    let systemImage: String
    let tint: Color
    let route: AppRoute

    var body: some View {
        NavigationLink(value: route) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: systemImage)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(tint)
                        .frame(width: 44, height: 44)
                        .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(tint.opacity(0.25), lineWidth: 1))
                    Spacer()
                }
                Spacer(minLength: 8)
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.foreground)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                HStack {
                    Text(cta.uppercased())
                        .font(.caption2.weight(.semibold))
                        .tracking(1.4)
                        .foregroundStyle(tint)
                    Spacer()
                    Image(systemName: "arrow.right").font(.caption).foregroundStyle(Theme.muted)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 176, alignment: .topLeading)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Theme.panel)
                    .overlay {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(RadialGradient(colors: [tint.opacity(0.18), .clear], center: .topTrailing, startRadius: 4, endRadius: 220))
                    }
            }
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
