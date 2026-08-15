//
//  ReviewViewModel.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import UIKit

final class ReviewViewModel {

    // MARK: - Properties

    private let reviewItems: [ReviewItem]
    private let correctAnswerCount: Int
    private let totalQuizTime: TimeInterval


    // MARK: - Init

    init(
        questions: [TriviaQuestion],
        userAnswers: [String?],
        questionTimes: [TimeInterval]
    ) {

        self.reviewItems = questions.enumerated().map { index, question in

            let userAnswer = userAnswers[index]

            let correctAnswer =
                HTMLDecoder.decode(question.correctAnswer)

            let decodedUserAnswer =
                HTMLDecoder.decode(userAnswer ?? "")

            let isCorrect =
                Self.normalize(correctAnswer) ==
                Self.normalize(decodedUserAnswer)

            return ReviewItem(
                question: HTMLDecoder.decode(question.question),
                correctAnswer: correctAnswer,
                userAnswer: userAnswer == nil
                    ? "No Answer"
                    : decodedUserAnswer,
                isCorrect: isCorrect,
                timeTaken: questionTimes[index]
            )
        }

        self.correctAnswerCount =
            reviewItems.filter {
                $0.isCorrect
            }.count

        self.totalQuizTime =
            questionTimes.reduce(0, +)
    }


    // MARK: - Computed Properties

    var numberOfQuestions: Int {
        reviewItems.count
    }

    var formattedTotalTime: String {

        let minutes =
            Int(totalQuizTime) / 60

        let seconds =
            Int(totalQuizTime) % 60

        return "\(minutes)m \(seconds)s"
    }

    var scoreText: String {

        let score =
            "\(correctAnswerCount)/\(numberOfQuestions)"

        return correctAnswerCount > numberOfQuestions / 2
            ? "⭐️ Score: \(score)"
            : "Score: \(score)"
    }

    var scoreColor: UIColor {

        correctAnswerCount > numberOfQuestions / 2
            ? .systemGreen
            : .systemRed
    }


    // MARK: - Public Methods

    func reviewItem(at index: Int) -> ReviewItem {
        reviewItems[index]
    }


    // MARK: - Private Helpers

    private static func normalize(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
    }
}
