//
//  QuizViewModel.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import Foundation

final class QuizViewModel {

    private let triviaService: TriviaServiceProtocol

    private let questionCount: Int
    private let difficulty: String
    private let categoryID: Int

    private(set) var questions: [TriviaQuestion] = []
    private(set) var currentQuestionIndex = 0
    private(set) var userAnswers: [String?] = []
    private(set) var questionTimes: [TimeInterval] = []

    private var timer: Timer?
    private var questionStartTime: Date?

    private(set) var remainingTime = 0

    var onQuestionsLoaded: (() -> Void)?
    var onTimerChanged: ((Int) -> Void)?
    var onQuestionChanged: (() -> Void)?
    var onQuizFinished: (() -> Void)?
    var onError: ((Error) -> Void)?

    var currentQuestion: TriviaQuestion? {
        guard currentQuestionIndex < questions.count else {
            return nil
        }

        return questions[currentQuestionIndex]
    }

    var isLastQuestion: Bool {
        currentQuestionIndex == questions.count - 1
    }

    init(
        questionCount: Int,
        difficulty: String,
        categoryID: Int,
        triviaService: TriviaServiceProtocol = TriviaService()
    ) {
        self.questionCount = questionCount
        self.difficulty = difficulty
        self.categoryID = categoryID
        self.triviaService = triviaService
    }

    deinit {
        stopTimer()
    }

    func fetchQuestions() {
        triviaService.fetchQuestions(
            amount: questionCount,
            categoryID: categoryID,
            difficulty: difficulty
        ) { [weak self] result in

            guard let self = self else {
                return
            }

            switch result {
            case .success(let questions):
                self.handleQuestionsLoaded(questions)

            case .failure(let error):
                DispatchQueue.main.async {
                    self.onError?(error)
                }
            }
        }
    }

    func selectAnswer(_ answer: String) {
        stopTimer()

        userAnswers[currentQuestionIndex] = answer
        recordQuestionTime()

        moveToNextQuestion()
    }

    func startTimer() {
        stopTimer()

        setInitialTime()
        questionStartTime = Date()

        onTimerChanged?(remainingTime)

        timer = Timer.scheduledTimer(
            withTimeInterval: 1,
            repeats: true
        ) { [weak self] _ in
            self?.updateTimer()
        }
    }

    private func handleQuestionsLoaded(
        _ questions: [TriviaQuestion]
    ) {
        self.questions = questions

        userAnswers = Array(
            repeating: nil,
            count: questions.count
        )

        questionTimes = Array(
            repeating: 0,
            count: questions.count
        )

        DispatchQueue.main.async {
            self.onQuestionsLoaded?()
        }
    }

    private func moveToNextQuestion() {
        if isLastQuestion {
            finishQuiz()
            return
        }

        currentQuestionIndex += 1

        DispatchQueue.main.async {
            self.onQuestionChanged?()
        }
    }

    private func finishQuiz() {
        stopTimer()

        DispatchQueue.main.async {
            self.onQuizFinished?()
        }
    }

    private func updateTimer() {
        remainingTime -= 1

        onTimerChanged?(remainingTime)

        if remainingTime <= 0 {
            timeUp()
        }
    }

    private func timeUp() {
        stopTimer()

        userAnswers[currentQuestionIndex] = nil
        recordQuestionTime()

        moveToNextQuestion()
    }

    private func recordQuestionTime() {
        guard let startTime = questionStartTime else {
            return
        }

        questionTimes[currentQuestionIndex] =
            Date().timeIntervalSince(startTime)

        questionStartTime = nil
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func setInitialTime() {
        switch difficulty.lowercased() {
        case "easy":
            remainingTime = 25

        case "medium":
            remainingTime = 20

        case "hard":
            remainingTime = 15

        default:
            remainingTime = 10
        }
    }
}
