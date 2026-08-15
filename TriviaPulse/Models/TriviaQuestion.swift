//
//  TriviaQuestion.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import Foundation
struct TriviaQuestion: Codable {
    let question: String
    let correctAnswer: String
    let incorrectAnswers: [String]
    let category: String
    let type: String

    enum CodingKeys: String, CodingKey {
        case question
        case correctAnswer = "correct_answer"
        case incorrectAnswers = "incorrect_answers"
        case category
        case type
    }
}
