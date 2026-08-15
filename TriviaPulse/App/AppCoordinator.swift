//
//  AppCoordinator.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import UIKit

import UIKit

final class AppCoordinator {

    // MARK: - Properties

    private let navigationController: UINavigationController

    // MARK: - Initialization

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    // MARK: - Public

    func start() {
        showMainMenu()
    }

    // MARK: - Navigation

    private func showMainMenu() {

        let viewModel = MainMenuViewModel()

        let viewController = MainMenuViewController(
            viewModel: viewModel
        )

        viewModel.onStartQuiz = { [weak self] settings in
            
            print("Coordinator: onStartQuiz")

            self?.showQuiz(using: settings)
        }

        navigationController.setViewControllers(
            [viewController],
            animated: false
        )
    }

    private func showQuiz(using settings: QuizSettings) {

        print("Coordinator: showQuiz")

        let viewModel = QuizViewModel(
            questionCount: settings.questionCount,
            difficulty: settings.difficulty,
            categoryID: settings.categoryID
        )

        let viewController = QuizViewController(
            viewModel: viewModel
        )

        viewModel.onQuizFinished = { [weak self] in

            self?.showReview(
                questions: viewModel.questions,
                userAnswers: viewModel.userAnswers,
                questionTimes: viewModel.questionTimes
            )
        }

        navigationController.pushViewController(
            viewController,
            animated: true
        )
    }

    private func showReview(
        questions: [TriviaQuestion],
        userAnswers: [String?],
        questionTimes: [TimeInterval]
    ) {

        let reviewVM = ReviewViewModel(
            questions: questions,
            userAnswers: userAnswers,
            questionTimes: questionTimes
        )

        let reviewVC = ReviewViewController(
            viewModel: reviewVM
        ){ [weak self] in
            self?.showMainMenu()
        }
        
        navigationController.pushViewController(
            reviewVC,
            animated: true
        )
    }
}
