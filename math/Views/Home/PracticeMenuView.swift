//
//  PracticeMenuView.swift
//  math
//
//  The operation selector. Ports `app/(app)/practice/page.tsx`: four cards
//  routing to each operation's practice setup.
//

import SwiftUI

// MARK: - Practice Menu

struct PracticeMenuView: View {
    private let cards: [(title: String, description: String, op: MilestoneOp, route: AppRoute, icon: String)] = [
        ("Addition", "Number bonds, complements, and fast sum practice.", .add, .addition, "plus"),
        ("Multiplication", "Times tables and multiplication fluency.", .mult, .multiplication, "multiply"),
        ("Subtraction", "Subtraction facts and clean mental reps.", .sub, .subtraction, "minus"),
        ("Division", "Division facts and clean integer-answer practice.", .div, .division, "divide")
    ]

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(cards, id: \.title) { card in
                        NavigationLink(value: card.route) {
                            HStack(spacing: 14) {
                                Image(systemName: card.icon)
                                    .font(.title2.weight(.semibold))
                                    .foregroundStyle(Theme.opColor(card.op))
                                    .frame(width: 50, height: 50)
                                    .background(Theme.opColor(card.op).opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(card.title).font(.title3.weight(.semibold)).foregroundStyle(Theme.foreground)
                                    Text(card.description).font(.footnote).foregroundStyle(Theme.muted)
                                        .multilineTextAlignment(.leading)
                                }
                                Spacer()
                                Image(systemName: "arrow.right").foregroundStyle(Theme.muted)
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .panel()
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Practice")
        .navigationBarTitleDisplayMode(.inline)
    }
}
