//
//  LearnView.swift
//  math
//
//  The strategy library list + article reader. Ports the `/learn` and
//  `/learn/[slug]` flow: a category filter over the post list, then a detail
//  reader. Content comes from `LearnLibrary` (see its header note).
//

import SwiftUI

// MARK: - Learn List

struct LearnView: View {
    @State private var selectedCategory: MilestoneOp?

    private var visiblePosts: [LearnPost] {
        guard let selectedCategory else { return LearnLibrary.all }
        return LearnLibrary.posts(in: selectedCategory)
    }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    categoryFilter
                    ForEach(visiblePosts) { post in
                        NavigationLink(value: AppRoute.learnPost(post.slug)) {
                            postCard(post)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Learn")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var categoryFilter: some View {
        FlowRow(spacing: 8) {
            Button("All") { selectedCategory = nil }
                .buttonStyle(PillButtonStyle(selected: selectedCategory == nil))
            ForEach(LearnLibrary.categories) { category in
                Button(category.label) { selectedCategory = category }
                    .buttonStyle(PillButtonStyle(selected: selectedCategory == category))
            }
        }
    }

    private func postCard(_ post: LearnPost) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(post.category.label.uppercased())
                .font(.caption2).tracking(1.6)
                .foregroundStyle(Theme.opColor(post.category))
            Text(post.title).font(.title3.weight(.semibold)).foregroundStyle(Theme.foreground)
            Text(post.excerpt).font(.footnote).foregroundStyle(Theme.muted)
                .multilineTextAlignment(.leading)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .panel()
    }
}

// MARK: - Learn Detail

struct LearnDetailView: View {
    let slug: String

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                if let post = LearnLibrary.post(slug: slug) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(post.category.label.uppercased())
                            .font(.caption2).tracking(1.6)
                            .foregroundStyle(Theme.opColor(post.category))
                        Text(post.title)
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(Theme.foreground)
                        ForEach(Array(post.body.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.body)
                                .foregroundStyle(Theme.foreground.opacity(0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                } else {
                    Text("Article not found.").foregroundStyle(Theme.muted).padding(40)
                }
            }
        }
        .navigationTitle("Learn")
        .navigationBarTitleDisplayMode(.inline)
    }
}
