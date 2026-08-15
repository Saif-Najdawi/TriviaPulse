//
//  ReviewItem.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import Foundation

struct ReviewItem {

    let question: String
    let correctAnswer: String
    let userAnswer: String
    let isCorrect: Bool
    let timeTaken: TimeInterval
}
