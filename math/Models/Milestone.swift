//
//  Milestone.swift
//  math
//
//  Faithful port of `lib/milestones.ts` — the 339-entry milestone catalogue
//  (65 each for add/sub/mult/div + 18 Optiver), plus the helper functions and
//  Optiver badge derivation from session scores.
//

import Foundation

// MARK: - Milestone

/// Catalogue milestone. Mirrors the `Milestone` type in `lib/milestones.ts`
/// (distinct from the range-bearing `DrillMilestone`).
struct Milestone: Identifiable, Hashable {
    let id: String
    let op: MilestoneOp
    let label: String
    let description: String
    let order: Int
}

// MARK: - Catalogue

enum Milestones {

    /// Mirrors `OPTIVER_SCORE_THRESHOLDS`.
    static let optiverScoreThresholds: [(id: String, threshold: Int)] = [
        ("O2", 10), ("O3", 15), ("O4", 20), ("O5", 25), ("O6", 30),
        ("O7", 35), ("O8", 40), ("O9", 45), ("O10", 50), ("O11", 55),
        ("O12", 60), ("O13", 65), ("O14", 70), ("O15", 75), ("O16", 80)
    ]

    // MARK: Helpers

    /// Mirrors `getMilestonesForOp`.
    static func milestones(for op: MilestoneOp) -> [Milestone] {
        all.filter { $0.op == op }.sorted { $0.order < $1.order }
    }

    /// Mirrors `getMilestoneById`.
    static func milestone(id: String) -> Milestone? {
        all.first { $0.id == id }
    }

    /// Mirrors `getNextMilestone`.
    static func nextMilestone(for op: MilestoneOp, completedIds: Set<String>, autoCompletedIds: Set<String>? = nil) -> Milestone? {
        let combined: Set<String>
        if let autoCompletedIds, !autoCompletedIds.isEmpty {
            combined = completedIds.union(autoCompletedIds)
        } else {
            combined = completedIds
        }
        return milestones(for: op).first { !combined.contains($0.id) }
    }

    /// Mirrors `getCompletedOptiverMilestoneIds`.
    static func completedOptiverIds(sessions: [(score: Int?, isPerfect: Bool)]) -> Set<String> {
        var completed = Set<String>()
        guard !sessions.isEmpty else { return completed }

        completed.insert("O1")

        var maxScore = 0
        var perfectCount = 0
        for session in sessions {
            let score = session.score ?? 0
            if score > maxScore { maxScore = score }
            if score >= 80 { perfectCount += 1 }
        }

        for entry in optiverScoreThresholds where maxScore >= entry.threshold {
            completed.insert(entry.id)
        }

        if perfectCount >= 3 { completed.insert("O17") }
        if perfectCount >= 5 { completed.insert("O18") }

        return completed
    }

    // MARK: Data

    /// Convenience constructor to keep the catalogue compact.
    private static func m(_ id: String, _ op: MilestoneOp, _ label: String, _ description: String, _ order: Int) -> Milestone {
        Milestone(id: id, op: op, label: label, description: description, order: order)
    }

    /// The full 339-entry catalogue (mirrors `MILESTONES`).
    static let all: [Milestone] = additions + subtractions + multiplications + divisions + optivers

    // MARK: Addition (A1–A65)

    private static let additions: [Milestone] = [
        m("A1", .add, "Add within 5", "Memorize single-digit sums up to 5", 1),
        m("A2", .add, "Add within 10", "Memorize single-digit sums up to 10", 2),
        m("A3", .add, "Add within 15", "Memorize single-digit sums up to 15", 3),
        m("A4", .add, "Add within 18", "Master all single-digit addition facts", 4),
        m("A5", .add, "Complements to 10", "Instantly recognize number pairs that make 10", 5),
        m("A6", .add, "Complements to 20", "Instantly recognize number pairs that make 20", 6),
        m("A7", .add, "Complements to 50", "Recognize common pairs that complete 50", 7),
        m("A8", .add, "Complements to 100", "Recognize common pairs that complete 100", 8),
        m("A9", .add, "Doubles to 10", "Memorize doubles from 1+1 through 5+5", 9),
        m("A10", .add, "Doubles to 20", "Memorize doubles from 6+6 through 10+10", 10),
        m("A11", .add, "Near doubles", "Use double-plus-one and double-minus-one patterns", 11),
        m("A12", .add, "Bridging through 10", "Add by making 10 first", 12),
        m("A13", .add, "Single-digit random mix", "Answer random single-digit addition facts instantly", 13),
        m("A14", .add, "Single-digit speed", "Solve single-digit addition under time pressure", 14),
        m("A15", .add, "Missing addends", "Fill in missing numbers quickly in addition equations", 15),
        m("A16", .add, "2-digit + single-digit (no carry)", "Add a single digit to a 2-digit number without carrying", 16),
        m("A17", .add, "2-digit + single-digit (carry)", "Add a single digit to a 2-digit number with carrying", 17),
        m("A18", .add, "2-digit + single-digit mixed", "Solve mixed 2-digit plus single-digit problems mentally", 18),
        m("A19", .add, "2-digit + 10s", "Add round tens quickly to 2-digit numbers", 19),
        m("A20", .add, "2-digit + 2-digit (no carry)", "Add 2-digit numbers without carrying", 20),
        m("A21", .add, "2-digit + 2-digit (one carry)", "Add 2-digit numbers with one carry", 21),
        m("A22", .add, "2-digit + 2-digit (double carry)", "Add 2-digit numbers with carrying across both places", 22),
        m("A23", .add, "2-digit + 2-digit mixed", "Solve mixed 2-digit addition mentally", 23),
        m("A24", .add, "Add by place value", "Split tens and ones to add cleanly", 24),
        m("A25", .add, "Make a round number", "Use compensation to hit 10, 50, or 100 first", 25),
        m("A26", .add, "Compensation by 1 or 2", "Adjust numbers slightly to make mental addition easier", 26),
        m("A27", .add, "Compensation by 5 or 10", "Use larger compensation moves to simplify sums", 27),
        m("A28", .add, "2-digit + 2-digit speed", "Add 2-digit numbers quickly under time pressure", 28),
        m("A29", .add, "3-number 2-digit sums", "Add three 2-digit numbers mentally", 29),
        m("A30", .add, "4-number 2-digit sums", "Add four 2-digit numbers mentally", 30),
        m("A31", .add, "3-digit + single-digit", "Add a single digit to a 3-digit number mentally", 31),
        m("A32", .add, "3-digit + 10s", "Add round tens to 3-digit numbers mentally", 32),
        m("A33", .add, "3-digit + 100s", "Add round hundreds to 3-digit numbers mentally", 33),
        m("A34", .add, "3-digit + 2-digit (no carry)", "Add 2-digit numbers to 3-digit numbers without carrying", 34),
        m("A35", .add, "3-digit + 2-digit (carry)", "Add 2-digit numbers to 3-digit numbers with carrying", 35),
        m("A36", .add, "3-digit + 2-digit mixed", "Solve mixed 3-digit plus 2-digit addition mentally", 36),
        m("A37", .add, "3-digit + 3-digit (no carry)", "Add 3-digit numbers without carrying", 37),
        m("A38", .add, "3-digit + 3-digit (one carry)", "Add 3-digit numbers with one carry", 38),
        m("A39", .add, "3-digit + 3-digit (multi-carry)", "Add 3-digit numbers with multiple carries", 39),
        m("A40", .add, "3-digit + 3-digit mixed", "Solve mixed 3-digit addition mentally", 40),
        m("A41", .add, "Add around 100", "Use base-100 thinking for nearby numbers", 41),
        m("A42", .add, "Add around 1000", "Use base-1000 thinking for nearby numbers", 42),
        m("A43", .add, "Close-gap addition", "Shift values between numbers to create cleaner sums", 43),
        m("A44", .add, "Friendly number regrouping", "Reorder sums to make addition easier", 44),
        m("A45", .add, "Two-step compensation", "Use multiple adjustments to simplify awkward sums", 45),
        m("A46", .add, "3-number mixed sums", "Add three mixed-size numbers efficiently", 46),
        m("A47", .add, "4-number mixed sums", "Add four mixed-size numbers efficiently", 47),
        m("A48", .add, "5-number chains", "Maintain accuracy across longer addition chains", 48),
        m("A49", .add, "Running totals", "Keep a rolling mental sum while numbers are added one by one", 49),
        m("A50", .add, "Add and hold", "Compute a sum and retain it accurately in working memory", 50),
        m("A51", .add, "Chunked addition", "Break long sums into smaller mental chunks", 51),
        m("A52", .add, "Fast estimation", "Estimate sums quickly using rounding", 52),
        m("A53", .add, "Exact vs estimate", "Choose when to estimate and when to compute exactly", 53),
        m("A54", .add, "Add decimals to tenths", "Add simple decimal values mentally", 54),
        m("A55", .add, "Add decimals to hundredths", "Add more precise decimal values mentally", 55),
        m("A56", .add, "Mixed whole numbers and decimals", "Combine integers and decimals cleanly", 56),
        m("A57", .add, "Timed 2-digit sprints", "Add 2-digit numbers rapidly under strict time limits", 57),
        m("A58", .add, "Timed 3-digit sprints", "Add 3-digit numbers rapidly under strict time limits", 58),
        m("A59", .add, "Timed chain sums", "Solve multi-number sums quickly under time pressure", 59),
        m("A60", .add, "Accuracy under pressure", "Maintain precision while adding at speed", 60),
        m("A61", .add, "Mixed addition patterns", "Handle a variety of addition patterns in one drill", 61),
        m("A62", .add, "Quant-style quick sums", "Solve short addition bursts at interview pace", 62),
        m("A63", .add, "Quant chain addition", "Handle chained sums with minimal hesitation", 63),
        m("A64", .add, "Addition under verbal pressure", "Maintain mental addition speed while processing prompts quickly", 64),
        m("A65", .add, "Quant addition mastery", "Perform addition at quant interview speed and accuracy", 65)
    ]

    // MARK: Subtraction (S1–S65)

    private static let subtractions: [Milestone] = [
        m("S1", .sub, "Subtract within 5", "Memorize single-digit subtraction facts within 5", 1),
        m("S2", .sub, "Subtract within 10", "Memorize single-digit subtraction facts within 10", 2),
        m("S3", .sub, "Subtract within 15", "Memorize single-digit subtraction facts within 15", 3),
        m("S4", .sub, "Subtract within 18", "Master all single-digit subtraction facts", 4),
        m("S5", .sub, "Difference to 10", "Instantly recognize how far a number is from 10", 5),
        m("S6", .sub, "Difference to 20", "Instantly recognize how far a number is from 20", 6),
        m("S7", .sub, "Difference to 50", "Recognize common gaps to 50", 7),
        m("S8", .sub, "Difference to 100", "Recognize common gaps to 100", 8),
        m("S9", .sub, "Subtract from 10", "Subtract single digits from 10 instantly", 9),
        m("S10", .sub, "Subtract from 20", "Subtract quickly from numbers up to 20", 10),
        m("S11", .sub, "Subtract from 100", "Subtract quickly from 100 using complements", 11),
        m("S12", .sub, "Fact families", "Use addition-subtraction relationships to recall differences fast", 12),
        m("S13", .sub, "Single-digit random mix", "Answer random single-digit subtraction facts instantly", 13),
        m("S14", .sub, "Single-digit speed", "Solve single-digit subtraction under time pressure", 14),
        m("S15", .sub, "Missing subtrahends", "Fill in missing numbers quickly in subtraction equations", 15),
        m("S16", .sub, "2-digit − single-digit (no borrow)", "Subtract a single digit from a 2-digit number without borrowing", 16),
        m("S17", .sub, "2-digit − single-digit (borrow)", "Subtract a single digit from a 2-digit number with borrowing", 17),
        m("S18", .sub, "2-digit − single-digit mixed", "Solve mixed 2-digit minus single-digit problems mentally", 18),
        m("S19", .sub, "2-digit − 10s", "Subtract round tens quickly from 2-digit numbers", 19),
        m("S20", .sub, "2-digit − 2-digit (no borrow)", "Subtract 2-digit numbers without borrowing", 20),
        m("S21", .sub, "2-digit − 2-digit (one borrow)", "Subtract 2-digit numbers with one borrow", 21),
        m("S22", .sub, "2-digit − 2-digit (double borrow)", "Subtract 2-digit numbers with borrowing across both places", 22),
        m("S23", .sub, "2-digit − 2-digit mixed", "Solve mixed 2-digit subtraction mentally", 23),
        m("S24", .sub, "Subtract by place value", "Split tens and ones to subtract cleanly", 24),
        m("S25", .sub, "Count up to subtract", "Find differences by counting up from the smaller number", 25),
        m("S26", .sub, "Bridge through 10", "Subtract by stepping through 10 first", 26),
        m("S27", .sub, "Bridge through 100", "Subtract by stepping through 100 first", 27),
        m("S28", .sub, "Compensation by 1 or 2", "Adjust numbers slightly to simplify subtraction", 28),
        m("S29", .sub, "Compensation by 5 or 10", "Use larger compensation moves to simplify differences", 29),
        m("S30", .sub, "2-digit subtraction speed", "Subtract 2-digit numbers quickly under time pressure", 30),
        m("S31", .sub, "3-digit − single-digit", "Subtract a single digit from a 3-digit number mentally", 31),
        m("S32", .sub, "3-digit − 10s", "Subtract round tens from 3-digit numbers mentally", 32),
        m("S33", .sub, "3-digit − 100s", "Subtract round hundreds from 3-digit numbers mentally", 33),
        m("S34", .sub, "3-digit − 2-digit (no borrow)", "Subtract 2-digit numbers from 3-digit numbers without borrowing", 34),
        m("S35", .sub, "3-digit − 2-digit (borrow)", "Subtract 2-digit numbers from 3-digit numbers with borrowing", 35),
        m("S36", .sub, "3-digit − 2-digit mixed", "Solve mixed 3-digit minus 2-digit subtraction mentally", 36),
        m("S37", .sub, "3-digit − 3-digit (no borrow)", "Subtract 3-digit numbers without borrowing", 37),
        m("S38", .sub, "3-digit − 3-digit (one borrow)", "Subtract 3-digit numbers with one borrow", 38),
        m("S39", .sub, "3-digit − 3-digit (multi-borrow)", "Subtract 3-digit numbers with multiple borrows", 39),
        m("S40", .sub, "3-digit − 3-digit mixed", "Solve mixed 3-digit subtraction mentally", 40),
        m("S41", .sub, "Subtract around 100", "Use base-100 thinking for nearby numbers", 41),
        m("S42", .sub, "Subtract around 1000", "Use base-1000 thinking for nearby numbers", 42),
        m("S43", .sub, "Subtract from round numbers", "Subtract efficiently from 50, 100, 500, and 1000", 43),
        m("S44", .sub, "Friendly difference regrouping", "Reframe subtraction into easier mental chunks", 44),
        m("S45", .sub, "Two-step subtraction", "Subtract in two clean mental steps for awkward numbers", 45),
        m("S46", .sub, "Three-step subtraction", "Handle harder subtraction by chaining multiple mental steps", 46),
        m("S47", .sub, "3-number mixed subtraction", "Subtract across three numbers while staying organized", 47),
        m("S48", .sub, "4-number mixed subtraction", "Handle longer subtraction chains accurately", 48),
        m("S49", .sub, "Running differences", "Keep a rolling mental result while subtracting one number at a time", 49),
        m("S50", .sub, "Subtract and hold", "Compute a difference and retain it accurately in working memory", 50),
        m("S51", .sub, "Chunked subtraction", "Break hard subtraction into smaller mental chunks", 51),
        m("S52", .sub, "Fast estimation", "Estimate differences quickly using rounding", 52),
        m("S53", .sub, "Exact vs estimate", "Choose when to estimate and when to compute exactly", 53),
        m("S54", .sub, "Subtract decimals to tenths", "Subtract simple decimal values mentally", 54),
        m("S55", .sub, "Subtract decimals to hundredths", "Subtract more precise decimal values mentally", 55),
        m("S56", .sub, "Mixed whole numbers and decimals", "Combine integers and decimals cleanly in subtraction", 56),
        m("S57", .sub, "Timed 2-digit sprints", "Subtract 2-digit numbers rapidly under strict time limits", 57),
        m("S58", .sub, "Timed 3-digit sprints", "Subtract 3-digit numbers rapidly under strict time limits", 58),
        m("S59", .sub, "Timed subtraction chains", "Solve multi-step differences quickly under time pressure", 59),
        m("S60", .sub, "Accuracy under pressure", "Maintain precision while subtracting at speed", 60),
        m("S61", .sub, "Mixed subtraction patterns", "Handle a variety of subtraction patterns in one drill", 61),
        m("S62", .sub, "Quant-style quick differences", "Solve short subtraction bursts at interview pace", 62),
        m("S63", .sub, "Quant chain subtraction", "Handle chained subtraction with minimal hesitation", 63),
        m("S64", .sub, "Subtraction under verbal pressure", "Maintain subtraction speed while processing prompts quickly", 64),
        m("S65", .sub, "Quant subtraction mastery", "Perform subtraction at quant interview speed and accuracy", 65)
    ]

    // MARK: Multiplication (M1–M65)

    private static let multiplications: [Milestone] = [
        m("M1", .mult, "Times tables ×1–×2", "Memorize multiplication facts for 1 and 2", 1),
        m("M2", .mult, "Times tables ×3", "Memorize multiplication facts for 3", 2),
        m("M3", .mult, "Times tables ×4", "Memorize multiplication facts for 4", 3),
        m("M4", .mult, "Times tables ×5", "Memorize multiplication facts for 5", 4),
        m("M5", .mult, "Times tables ×6", "Memorize multiplication facts for 6", 5),
        m("M6", .mult, "Times tables ×7", "Memorize multiplication facts for 7", 6),
        m("M7", .mult, "Times tables ×8", "Memorize multiplication facts for 8", 7),
        m("M8", .mult, "Times tables ×9", "Memorize multiplication facts for 9", 8),
        m("M9", .mult, "Times tables ×10–×11", "Memorize multiplication facts for 10 and 11", 9),
        m("M10", .mult, "Times tables ×12", "Memorize multiplication facts for 12", 10),
        m("M11", .mult, "Mixed tables ×1–×5", "Answer any multiplication fact from 1 to 5 randomly", 11),
        m("M12", .mult, "Mixed tables ×1–×9", "Answer any multiplication fact from 1 to 9 randomly", 12),
        m("M13", .mult, "Mixed tables ×1–×12", "Answer any multiplication fact from 1 to 12 instantly", 13),
        m("M14", .mult, "Reverse facts", "Identify missing factors quickly (e.g. 7 × ? = 56)", 14),
        m("M15", .mult, "Same-table speed", "Solve one times table under time pressure", 15),
        m("M16", .mult, "Random-table speed", "Solve mixed multiplication facts under time pressure", 16),
        m("M17", .mult, "Multiply by 10", "Use place value to multiply by 10 instantly", 17),
        m("M18", .mult, "Multiply by 100", "Use place value to multiply by 100 instantly", 18),
        m("M19", .mult, "Multiply by 5", "Use halving/doubling tricks to multiply by 5", 19),
        m("M20", .mult, "Multiply by 25", "Use divide-by-4 patterns to multiply by 25", 20),
        m("M21", .mult, "Multiply by 50", "Use half-and-times-100 strategy", 21),
        m("M22", .mult, "Multiply by 9", "Use near-10 strategy for multiplying by 9", 22),
        m("M23", .mult, "Multiply by 11", "Use digit pattern shortcuts for multiplying by 11", 23),
        m("M24", .mult, "Multiply by 12", "Use ×10 + ×2 breakdown for multiplying by 12", 24),
        m("M25", .mult, "Doubling numbers", "Quickly double any number mentally", 25),
        m("M26", .mult, "Halving numbers", "Quickly halve even numbers mentally", 26),
        m("M27", .mult, "Double-and-half", "Simplify multiplication using doubling and halving", 27),
        m("M28", .mult, "Break apart numbers", "Use distributive property to split products", 28),
        m("M29", .mult, "1-digit × 2-digit (no carry)", "Multiply without carrying", 29),
        m("M30", .mult, "1-digit × 2-digit (carry)", "Multiply with carrying", 30),
        m("M31", .mult, "1-digit × 2-digit mixed", "Solve mixed 1-digit by 2-digit problems", 31),
        m("M32", .mult, "1-digit × teens", "Multiply quickly by numbers 11–19", 32),
        m("M33", .mult, "1-digit × tens", "Multiply quickly by 20, 30, 40, etc.", 33),
        m("M34", .mult, "1-digit × numbers ending in 5", "Handle numbers like 35, 45, 65 quickly", 34),
        m("M35", .mult, "1-digit × 2-digit speed", "Solve 1-digit × 2-digit under time pressure", 35),
        m("M36", .mult, "1-digit × 3-digit (no carry)", "Multiply 1-digit by 3-digit without carrying", 36),
        m("M37", .mult, "1-digit × 3-digit (carry)", "Multiply 1-digit by 3-digit with carrying", 37),
        m("M38", .mult, "1-digit × 3-digit mixed", "Solve mixed 3-digit multiplication mentally", 38),
        m("M39", .mult, "1-digit × 3-digit speed", "Solve 3-digit multiplication under time pressure", 39),
        m("M40", .mult, "2-digit × 10s", "Multiply 2-digit numbers by multiples of 10", 40),
        m("M41", .mult, "2-digit × 5", "Multiply 2-digit numbers by 5 efficiently", 41),
        m("M42", .mult, "2-digit × 25", "Use divide-by-4 pattern for 25", 42),
        m("M43", .mult, "2-digit × 50", "Use half-and-100 shortcut", 43),
        m("M44", .mult, "2-digit × 11", "Apply digit expansion trick", 44),
        m("M45", .mult, "2-digit × teens", "Multiply 2-digit numbers by 11–19", 45),
        m("M46", .mult, "2-digit × 2-digit (no carry)", "Multiply without carrying", 46),
        m("M47", .mult, "2-digit × 2-digit (light carry)", "Multiply with minimal carrying", 47),
        m("M48", .mult, "2-digit × 2-digit mixed easy", "Solve easier 2-digit products", 48),
        m("M49", .mult, "2-digit × 2-digit mixed medium", "Solve moderate 2-digit products", 49),
        m("M50", .mult, "2-digit × 2-digit mixed hard", "Solve harder 2-digit products", 50),
        m("M51", .mult, "2-digit × 2-digit decomposition", "Break products into parts mentally", 51),
        m("M52", .mult, "2-digit × 2-digit speed", "Solve quickly under time pressure", 52),
        m("M53", .mult, "Near-10 multiplication", "Use base-10 shortcuts", 53),
        m("M54", .mult, "Near-50 multiplication", "Use mid-base shortcuts", 54),
        m("M55", .mult, "Near-100 multiplication", "Use base-100 shortcuts", 55),
        m("M56", .mult, "Above/below base", "Handle numbers slightly above or below base values", 56),
        m("M57", .mult, "Squares 1–15", "Memorize squares through 15", 57),
        m("M58", .mult, "Squares 16–25", "Memorize squares through 25", 58),
        m("M59", .mult, "Squares ending in 5", "Use shortcut for numbers ending in 5", 59),
        m("M60", .mult, "Three-factor products", "Multiply three numbers efficiently", 60),
        m("M61", .mult, "Reorder for speed", "Rearrange factors for faster solving", 61),
        m("M62", .mult, "Grouping strategy", "Group factors intelligently", 62),
        m("M63", .mult, "Timed multiplication sprint", "Solve rapidly under strict time limits", 63),
        m("M64", .mult, "Mixed multiplication drill", "Handle mixed difficulty multiplication", 64),
        m("M65", .mult, "Quant multiplication mastery", "Perform multiplication at quant interview speed", 65)
    ]

    // MARK: Division (D1–D65)

    private static let divisions: [Milestone] = [
        m("D1", .div, "Tables ÷1–÷2", "Memorize exact division facts using 1 and 2", 1),
        m("D2", .div, "Tables ÷3", "Memorize exact division facts using 3", 2),
        m("D3", .div, "Tables ÷4", "Memorize exact division facts using 4", 3),
        m("D4", .div, "Tables ÷5", "Memorize exact division facts using 5", 4),
        m("D5", .div, "Tables ÷6", "Memorize exact division facts using 6", 5),
        m("D6", .div, "Tables ÷7", "Memorize exact division facts using 7", 6),
        m("D7", .div, "Tables ÷8", "Memorize exact division facts using 8", 7),
        m("D8", .div, "Tables ÷9", "Memorize exact division facts using 9", 8),
        m("D9", .div, "Tables ÷10–÷11", "Memorize exact division facts using 10 and 11", 9),
        m("D10", .div, "Tables ÷12", "Memorize exact division facts using 12", 10),
        m("D11", .div, "Mixed table division ÷1–÷5", "Answer exact division facts from 1 to 5 in random order", 11),
        m("D12", .div, "Mixed table division ÷1–÷9", "Answer exact division facts from 1 to 9 in random order", 12),
        m("D13", .div, "Mixed table division ÷1–÷12", "Answer exact division facts from 1 to 12 instantly", 13),
        m("D14", .div, "Missing factors", "Use multiplication intuition to recover missing quotients quickly", 14),
        m("D15", .div, "Division fact families", "Link multiplication and division facts for instant recall", 15),
        m("D16", .div, "Exact division speed", "Solve exact division facts under time pressure", 16),
        m("D17", .div, "Halves", "Find halves of numbers instantly", 17),
        m("D18", .div, "Quarters", "Find quarters of numbers instantly", 18),
        m("D19", .div, "Thirds", "Recognize and compute simple division by 3 quickly", 19),
        m("D20", .div, "Fifths", "Recognize and compute simple division by 5 quickly", 20),
        m("D21", .div, "Tenths", "Divide by 10 instantly using place value", 21),
        m("D22", .div, "Hundredths place shift", "Divide by 100 instantly using place value", 22),
        m("D23", .div, "Divide by 2 and 4", "Use halving and quartering for quick division", 23),
        m("D24", .div, "Divide by 5 and 10", "Use place-value and scaling shortcuts for 5 and 10", 24),
        m("D25", .div, "Divide by 8", "Use repeated halving to divide by 8 efficiently", 25),
        m("D26", .div, "Divide by 9", "Use multiplication recall and factor intuition for 9", 26),
        m("D27", .div, "Divide by 11 and 12", "Use table recall and structure for 11 and 12", 27),
        m("D28", .div, "2-digit ÷ 1-digit exact", "Divide 2-digit numbers by 1-digit divisors with exact answers", 28),
        m("D29", .div, "2-digit ÷ 1-digit near exact", "Solve almost-table divisions by adjusting to nearby exact facts", 29),
        m("D30", .div, "2-digit ÷ 1-digit mixed", "Handle mixed 2-digit division mentally", 30),
        m("D31", .div, "3-digit ÷ 1-digit exact", "Divide 3-digit numbers by 1-digit divisors with exact answers", 31),
        m("D32", .div, "3-digit ÷ 1-digit near exact", "Use nearby exact facts to simplify 3-digit division", 32),
        m("D33", .div, "3-digit ÷ 1-digit mixed", "Handle mixed 3-digit division mentally", 33),
        m("D34", .div, "Divide round tens", "Divide numbers ending in 0 by common divisors quickly", 34),
        m("D35", .div, "Divide round hundreds", "Divide numbers ending in 00 by common divisors quickly", 35),
        m("D36", .div, "Cancel zeros first", "Simplify division by removing matching zeros", 36),
        m("D37", .div, "Divide by factorizing", "Break divisors into easier factors like 12 = 3 × 4", 37),
        m("D38", .div, "Split numerator cleanly", "Break numbers into parts that divide more easily", 38),
        m("D39", .div, "Successive division", "Apply division in two or more clean mental steps", 39),
        m("D40", .div, "Friendly quotient regrouping", "Reframe division into easier mental chunks", 40),
        m("D41", .div, "Exact or remainder", "Quickly decide whether division will be exact", 41),
        m("D42", .div, "Simple remainders", "Compute quotient and remainder for easy divisions", 42),
        m("D43", .div, "Remainders with larger numbers", "Track quotient and remainder in harder divisions", 43),
        m("D44", .div, "Closest multiple judgment", "Find the nearest clean multiple quickly", 44),
        m("D45", .div, "Estimate before dividing", "Use rough scaling to estimate quotients first", 45),
        m("D46", .div, "Exact vs estimate", "Choose when to estimate and when to solve exactly", 46),
        m("D47", .div, "Magnitude intuition", "Judge quotient size quickly before computing", 47),
        m("D48", .div, "Fractions from division", "Recognize division results as simple fractions", 48),
        m("D49", .div, "Decimals from simple division", "Convert easy divisions into decimal answers mentally", 49),
        m("D50", .div, "Divide decimals by whole numbers", "Handle decimal placement cleanly in simple division", 50),
        m("D51", .div, "Ratio simplification", "Reduce ratios by dividing both sides mentally", 51),
        m("D52", .div, "Common factor spotting", "Recognize shared factors quickly for simplification", 52),
        m("D53", .div, "Reduce before solving", "Simplify numbers before doing harder mental division", 53),
        m("D54", .div, "2-step mixed division", "Solve harder division by chaining two mental moves", 54),
        m("D55", .div, "3-step mixed division", "Handle more complex division through multiple clean steps", 55),
        m("D56", .div, "Division in chains", "Stay accurate across several division problems in sequence", 56),
        m("D57", .div, "Timed exact division sprints", "Solve exact division rapidly under strict time limits", 57),
        m("D58", .div, "Timed mixed 2-digit division", "Handle 2-digit mixed division under time pressure", 58),
        m("D59", .div, "Timed mixed 3-digit division", "Handle 3-digit mixed division under time pressure", 59),
        m("D60", .div, "Accuracy under pressure", "Maintain precision while dividing at speed", 60),
        m("D61", .div, "Mixed division patterns", "Handle a variety of division patterns in one drill", 61),
        m("D62", .div, "Quant-style quick quotients", "Solve short division bursts at interview pace", 62),
        m("D63", .div, "Quant ratio and division mix", "Handle quotients, simplifications, and ratios with minimal hesitation", 63),
        m("D64", .div, "Division under verbal pressure", "Maintain division speed while processing prompts quickly", 64),
        m("D65", .div, "Quant division mastery", "Perform division at quant interview speed and accuracy", 65)
    ]

    // MARK: Optiver (O1–O18)

    private static let optivers: [Milestone] = [
        m("O1", .optiver, "First attempt", "Complete your first 80-in-8 session", 1),
        m("O2", .optiver, "Score 10+", "Reach 10 correct answers in 8 minutes", 2),
        m("O3", .optiver, "Score 15+", "Reach 15 correct answers in 8 minutes", 3),
        m("O4", .optiver, "Score 20+", "Reach 20 correct answers in 8 minutes", 4),
        m("O5", .optiver, "Score 25+", "Reach 25 correct answers in 8 minutes", 5),
        m("O6", .optiver, "Score 30+", "Reach 30 correct answers in 8 minutes", 6),
        m("O7", .optiver, "Score 35+", "Reach 35 correct answers in 8 minutes", 7),
        m("O8", .optiver, "Score 40+", "Reach 40 correct answers in 8 minutes", 8),
        m("O9", .optiver, "Score 45+", "Reach 45 correct answers in 8 minutes", 9),
        m("O10", .optiver, "Score 50+", "Reach 50 correct answers in 8 minutes", 10),
        m("O11", .optiver, "Score 55+", "Reach 55 correct answers in 8 minutes", 11),
        m("O12", .optiver, "Score 60+", "Reach 60 correct answers in 8 minutes", 12),
        m("O13", .optiver, "Score 65+", "Reach 65 correct answers in 8 minutes", 13),
        m("O14", .optiver, "Score 70+", "Reach 70 correct answers in 8 minutes", 14),
        m("O15", .optiver, "Score 75+", "Reach 75 correct answers in 8 minutes", 15),
        m("O16", .optiver, "80 in 8", "Achieve a perfect 80 in 8", 16),
        m("O17", .optiver, "Consistent 80", "Hit 80 in 8 three times", 17),
        m("O18", .optiver, "Elite consistency", "Hit 80 in 8 five times", 18)
    ]
}
