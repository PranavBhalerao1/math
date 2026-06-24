//
//  OptiverTypes.swift
//  math
//
//  Ported from `lib/optiverTypes.ts`. The Optiver "80 in 8" mode is
//  multiple-choice, so it uses its own question shape rather than
//  `GeneratedProblem`.
//

import Foundation

// MARK: - Family & Difficulty

/// Mirrors `OptiverQuestionFamily`.
enum OptiverQuestionFamily: String, Codable, Hashable {
    case intAddSub = "int_add_sub"
    case intMulDiv = "int_mul_div"
    case decimal
    case fraction
}

/// Mirrors `OptiverDifficulty`.
enum OptiverDifficulty: String, Codable, Hashable {
    case easy
    case medium
    case hard
}

// MARK: - Question & Test

/// Mirrors `OptiverQuestion`.
struct OptiverQuestion: Identifiable, Hashable {
    let id: String
    let prompt: String
    let family: OptiverQuestionFamily
    let difficulty: OptiverDifficulty
    let correctAnswer: String
    let choices: [String]
    let correctIndex: Int
}

/// Mirrors `OptiverTest`.
struct OptiverTest: Hashable {
    let questions: [OptiverQuestion]
}
