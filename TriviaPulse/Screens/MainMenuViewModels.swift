//
//  MainMenuViewModel.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import Foundation

final class MainMenuViewModel {

    // MARK: - Callbacks

    var onStartQuiz: ((QuizSettings) -> Void)?
    var onCategoriesLoaded: (() -> Void)?
    var onError: ((String) -> Void)?
    var onValidationFailed: ((String) -> Void)?


    // MARK: - Data

    private(set) var categories: [(id: Int, name: String)] = []

    let questionCounts = [5, 10, 15, 20, 25]

    let difficulties = [
        "Easy",
        "Medium",
        "Hard"
    ]


    // MARK: - Selection State

    private(set) var selectedQuestionCount: Int?
    private(set) var selectedDifficulty: String?
    private(set) var selectedCategoryID: Int?


    // MARK: - Dependencies

    private let triviaService: TriviaServiceProtocol


    // MARK: - Init

    init(
        triviaService: TriviaServiceProtocol = TriviaService()
    ) {
        self.triviaService = triviaService
    }


    // MARK: - Public Methods

    func fetchCategories() {
        triviaService.fetchCategories { [weak self] result in

            guard let self = self else {
                return
            }

            switch result {

            case .success(let categories):

                self.categories = categories.map {
                    (
                        $0.id,
                        $0.name
                    )
                }

                DispatchQueue.main.async {
                    self.onCategoriesLoaded?()
                }

            case .failure(let error):

                DispatchQueue.main.async {
                    self.onError?(
                        error.localizedDescription
                    )
                }
            }
        }
    }


    func selectQuestionCount(at index: Int) {
        selectedQuestionCount = questionCounts[index]
    }


    func selectDifficulty(at index: Int) {
        selectedDifficulty = difficulties[index]
    }


    func selectCategory(at index: Int) {
        selectedCategoryID = categories[index].id
    }


    func startQuiz() {
        guard validateQuiz() else {
            return
        }

        guard
            let questionCount = selectedQuestionCount,
            let difficulty = selectedDifficulty,
            let categoryID = selectedCategoryID
        else {
            return
        }

        let settings = QuizSettings(
            questionCount: questionCount,
            difficulty: difficulty,
            categoryID: categoryID
        )

        onStartQuiz?(settings)
    }


    // MARK: - Private Helpers

    private func validateQuiz() -> Bool {

        guard selectedQuestionCount != nil else {
            onValidationFailed?(
                "Please select number of questions"
            )

            return false
        }

        guard selectedDifficulty != nil else {
            onValidationFailed?(
                "Please select difficulty"
            )

            return false
        }

        guard selectedCategoryID != nil else {
            onValidationFailed?(
                "Please select category"
            )

            return false
        }

        return true
    }
}
