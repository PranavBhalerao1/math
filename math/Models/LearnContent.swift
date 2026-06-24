//
//  LearnContent.swift
//  math
//
//  The strategy library. The web app sourced these from markdown files in
//  `content/learn/` (FEATURE_SUMMARY §8). Those files weren't part of the port,
//  so this provides a native, self-contained set of genuine mental-math
//  strategy posts across the same five categories. Content is authored here
//  rather than parsed from markdown at runtime.
//

import Foundation

// MARK: - Learn Post

struct LearnPost: Identifiable, Hashable {
    var id: String { slug }
    let slug: String
    let title: String
    let category: MilestoneOp
    let excerpt: String
    /// Body paragraphs (rendered as a simple article).
    let body: [String]
}

// MARK: - Learn Library

enum LearnLibrary {

    static let categories = MilestoneOp.allCases

    static func posts(in category: MilestoneOp) -> [LearnPost] {
        all.filter { $0.category == category }
    }

    static func post(slug: String) -> LearnPost? {
        all.first { $0.slug == slug }
    }

    static let all: [LearnPost] = [
        LearnPost(
            slug: "make-tens-first",
            title: "Make Tens First",
            category: .add,
            excerpt: "Bridge to the nearest ten, then add what's left.",
            body: [
                "When adding a single digit to a number near a ten, split the second number so you can land on a round ten first.",
                "Example: 8 + 5. Take 2 from the 5 to make 8 into 10, then add the remaining 3 → 13.",
                "Round numbers are easy anchors. Training yourself to reach for them removes most of the working-memory load from mental addition."
            ]
        ),
        LearnPost(
            slug: "add-left-to-right",
            title: "Add Left to Right",
            category: .add,
            excerpt: "Add the big place values first for fast estimates and exact sums.",
            body: [
                "Schools teach right-to-left carrying, but mentally it's faster to go left to right.",
                "Example: 47 + 38. Add tens first: 40 + 30 = 70. Then ones: 7 + 8 = 15. Combine: 70 + 15 = 85.",
                "This order gives you a running magnitude immediately, which is invaluable when you only need an estimate under time pressure."
            ]
        ),
        LearnPost(
            slug: "count-up-to-subtract",
            title: "Count Up to Subtract",
            category: .sub,
            excerpt: "Turn subtraction into easy forward addition.",
            body: [
                "Subtraction is just measuring the gap between two numbers. Counting up avoids borrowing entirely.",
                "Example: 83 − 67. Count up from 67: +3 reaches 70, then +13 reaches 83. The gap is 3 + 13 = 16.",
                "This is how cashiers make change, and it's far more reliable than borrowing across columns in your head."
            ]
        ),
        LearnPost(
            slug: "round-and-adjust",
            title: "Round and Adjust",
            category: .sub,
            excerpt: "Subtract a friendly round number, then correct.",
            body: [
                "Replace an awkward subtrahend with a round number, subtract, then add back the difference.",
                "Example: 152 − 98. Subtract 100 → 52, then add back the 2 you over-subtracted → 54.",
                "Compensation works because you control the error: you know exactly how much you rounded by."
            ]
        ),
        LearnPost(
            slug: "multiply-by-5-25-50",
            title: "Multiply by 5, 25, and 50",
            category: .mult,
            excerpt: "Use halving and place-value shifts for round multipliers.",
            body: [
                "×5 is ×10 then halve: 48 × 5 = 480 / 2 = 240.",
                "×50 is ×100 then halve: 48 × 50 = 4800 / 2 = 2400.",
                "×25 is ×100 then divide by 4: 48 × 25 = 4800 / 4 = 1200.",
                "These three multipliers appear constantly in finance maths, so make them reflexive."
            ]
        ),
        LearnPost(
            slug: "the-11-trick",
            title: "The ×11 Trick",
            category: .mult,
            excerpt: "Add neighbouring digits to multiply two-digit numbers by 11.",
            body: [
                "To multiply a two-digit number by 11, write the outer digits and put their sum in the middle.",
                "Example: 36 × 11. Outer digits 3 and 6; middle is 3 + 6 = 9 → 396.",
                "If the middle sum is 10 or more, carry: 57 × 11 → 5 (12) 7 → 627."
            ]
        ),
        LearnPost(
            slug: "halving-and-quartering",
            title: "Halving and Quartering",
            category: .div,
            excerpt: "Divide by 2, 4, and 8 with repeated halving.",
            body: [
                "Dividing by 4 is halving twice; dividing by 8 is halving three times.",
                "Example: 232 / 8. Halve to 116, halve to 58, halve to 29.",
                "Breaking a divisor into repeated halves keeps each step trivially small and accurate."
            ]
        ),
        LearnPost(
            slug: "divide-by-factoring",
            title: "Divide by Factoring",
            category: .div,
            excerpt: "Split a hard divisor into easy factors.",
            body: [
                "Any composite divisor can be split into factors you divide by in sequence.",
                "Example: 360 / 12. Since 12 = 3 × 4, do 360 / 4 = 90, then 90 / 3 = 30.",
                "Pick the factor order that keeps intermediate numbers clean — often divide by the larger factor first."
            ]
        ),
        LearnPost(
            slug: "pace-the-80-in-8",
            title: "Pace the 80 in 8",
            category: .optiver,
            excerpt: "Eight minutes, eighty questions — about six seconds each.",
            body: [
                "The Optiver test gives you 480 seconds for 80 questions: roughly 6 seconds per question.",
                "Net score is correct minus wrong, so a wild guess is negative expected value — only answer when you're confident or can eliminate to a coin flip.",
                "Track your pace per minute on the results screen and aim to hold a steady rhythm rather than sprinting and stalling."
            ]
        ),
        LearnPost(
            slug: "skip-and-return",
            title: "Skip and Return",
            category: .optiver,
            excerpt: "Protect your rhythm by not getting stuck.",
            body: [
                "On a benchmark this dense, a single hard question can cost you three easy ones.",
                "Because wrong answers are penalised, a clean fundamentals base — fast tables, complements, and decimal/fraction conversions — beats clever tricks.",
                "Drill the families that show up most (integer mul/div is the largest slice) so the easy points are automatic."
            ]
        )
    ]
}
