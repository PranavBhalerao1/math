//
//  OptiverGenerator+Build.swift
//  math
//
//  Test assembly from `lib/optiverGenerator.ts`: the category constraint
//  solver (`canPickCategory`/`pickCategory`/`buildCategoryOrder`), the scripted
//  difficulty curve, per-question assembly, validation, and the public
//  `buildOptiverTest` entry point.
//

import Foundation

extension OptiverGenerator {

    private typealias Counts = [TemplateCategory: Int]

    // MARK: Category selection

    /// Mirrors `canPickCategory`.
    private static func canPickCategory(_ candidate: TemplateCategory, _ counts: Counts, _ remaining: Int) -> Bool {
        let remainingAfter = remaining - 1
        var nextCounts = counts
        nextCounts[candidate, default: 0] += 1

        for category in templateCategories {
            let p = plan(category)
            let next = nextCounts[category, default: 0]
            if next > p.max { return false }
            if next + remainingAfter < p.min { return false }
        }

        var capacity = 0
        for category in templateCategories {
            capacity += plan(category).max - nextCounts[category, default: 0]
        }
        return capacity >= remainingAfter
    }

    /// Mirrors `pickCategory`.
    private static func pickCategory(_ counts: Counts, _ remaining: Int, _ rng: SeededRNG) -> TemplateCategory {
        let eligible = templateCategories.filter { category in
            counts[category, default: 0] < plan(category).max && canPickCategory(category, counts, remaining)
        }
        precondition(!eligible.isEmpty, "No eligible template categories left to pick.")

        let deficits = templateCategories.filter { counts[$0, default: 0] < plan($0).min }
        let totalDeficit = deficits.reduce(0) { $0 + (plan($1).min - counts[$1, default: 0]) }
        let forceDeficit = !deficits.isEmpty && (remaining <= totalDeficit + 2 || totalDeficit >= remaining)
        let forcedPool = forceDeficit ? eligible.filter { counts[$0, default: 0] < plan($0).min } : []
        let pool = forcedPool.isEmpty ? eligible : forcedPool

        let weights = pool.map { category -> Double in
            let p = plan(category)
            let current = counts[category, default: 0]
            let minGap = Double(max(0, p.min - current))
            let targetGap = Double(p.target - current)
            let targetBias = targetGap >= 0 ? 1 + targetGap / Double(max(1, p.target)) : 0.55
            let minBias = 1 + minGap * 1.8
            return p.weight * targetBias * minBias
        }

        return rng.weightedPick(pool, weights)
    }

    /// Mirrors `buildCategoryOrder`.
    private static func buildCategoryOrder(_ rng: SeededRNG) -> [TemplateCategory] {
        var order: [TemplateCategory] = []
        var counts: Counts = templateCategories.reduce(into: [:]) { $0[$1] = 0 }

        for i in 0..<testSize {
            let remaining = testSize - i
            let selected = pickCategory(counts, remaining, rng)
            counts[selected, default: 0] += 1
            order.append(selected)
        }

        for category in templateCategories {
            let count = counts[category, default: 0]
            let p = plan(category)
            precondition(count >= p.min && count <= p.max, "Category constraints violated for \(category.rawValue): \(count)")
        }
        return order
    }

    // MARK: Difficulty curve

    /// Mirrors `buildDifficultyCurve` (sums to exactly 80 entries).
    private static func buildDifficultyCurve() -> [OptiverDifficulty] {
        var curve: [OptiverDifficulty] = []
        curve += Array(repeating: .easy, count: 12)
        curve += Array(repeating: .medium, count: 6)
        curve += Array(repeating: .hard, count: 2)
        curve += Array(repeating: .easy, count: 8)
        curve += Array(repeating: .medium, count: 26)
        curve += Array(repeating: .hard, count: 6)
        curve += Array(repeating: .easy, count: 3)
        curve += Array(repeating: .medium, count: 7)
        curve += Array(repeating: .hard, count: 10)
        return curve
    }

    // MARK: Question assembly

    /// Mirrors `buildOptiverQuestion`.
    private static func buildOptiverQuestion(
        _ id: String,
        _ category: TemplateCategory,
        _ difficulty: OptiverDifficulty,
        _ correctIndex: Int,
        _ rng: SeededRNG
    ) -> OptiverQuestion {
        let draft = generateQuestionDraft(category, difficulty, rng)
        let distractors = selectDistractors(draft.correctAnswer, draft.distractorPool, rng)
        let choices = buildChoices(draft.correctAnswer, distractors, correctIndex, rng)

        return OptiverQuestion(
            id: id,
            prompt: draft.prompt,
            family: draft.family,
            difficulty: difficulty,
            correctAnswer: draft.correctAnswer,
            choices: choices,
            correctIndex: correctIndex
        )
    }

    /// Mirrors `validateOptiverTest`.
    private static func validateOptiverTest(_ test: OptiverTest) {
        precondition(test.questions.count == testSize, "Optiver test must contain exactly 80 questions.")

        var prompts = Set<String>()
        var indexCounts = [0, 0, 0, 0]
        for question in test.questions {
            precondition(!prompts.contains(question.prompt), "Duplicate prompt detected in Optiver test.")
            prompts.insert(question.prompt)

            precondition(question.choices.count == 4, "Each question must have exactly 4 choices.")
            precondition(Set(question.choices).count == 4, "Each question must have 4 unique choices.")
            precondition(question.correctIndex >= 0 && question.correctIndex <= 3, "Invalid correctIndex detected.")
            precondition(question.choices[question.correctIndex] == question.correctAnswer, "Correct answer must appear at correctIndex.")

            indexCounts[question.correctIndex] += 1
        }

        for count in indexCounts {
            precondition(count >= 15 && count <= 25, "Correct answer positions are not balanced.")
        }
    }

    // MARK: Public entry point

    /// Mirrors `buildOptiverTest`.
    static func buildOptiverTest(seed: SeededRNG.SeedValue? = nil) -> OptiverTest {
        let rng = SeededRNG(seed: seed)
        let difficulties = buildDifficultyCurve()
        precondition(difficulties.count == testSize, "Difficulty curve must contain 80 entries.")

        let categoryOrder = buildCategoryOrder(rng)
        var indexSeed: [Int] = []
        indexSeed += Array(repeating: 0, count: 20)
        indexSeed += Array(repeating: 1, count: 20)
        indexSeed += Array(repeating: 2, count: 20)
        indexSeed += Array(repeating: 3, count: 20)
        let indexPool = rng.shuffle(indexSeed)

        var questions: [OptiverQuestion] = []
        var promptSet = Set<String>()

        for i in 0..<testSize {
            let id = "optiver-\(i + 1)"
            let category = categoryOrder[i]
            let difficulty = difficulties[i]
            let correctIndex = indexPool[i]

            var question: OptiverQuestion? = nil
            var attempt = 0
            while attempt < 120 && question == nil {
                let candidate = buildOptiverQuestion(id, category, difficulty, correctIndex, rng)
                if !promptSet.contains(candidate.prompt) {
                    question = candidate
                    promptSet.insert(candidate.prompt)
                }
                attempt += 1
            }

            guard let resolved = question else {
                preconditionFailure("Failed to generate a unique Optiver question.")
            }
            questions.append(resolved)
        }

        let test = OptiverTest(questions: questions)
        validateOptiverTest(test)
        return test
    }
}
