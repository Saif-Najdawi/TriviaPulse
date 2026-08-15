//
//  MainMenuViewController+TextField.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import UIKit

extension MainMenuViewController: UITextFieldDelegate {

    // MARK: - Text Field Delegate

    func textFieldDidBeginEditing(
        _ textField: UITextField
    ) {

        switch textField {

        case questionCountTextField:
            selectFirstQuestionCount()

        case difficultyTextField:
            selectFirstDifficulty()

        case categoryTextField:
            selectFirstCategory()

        default:
            break
        }
    }

    // MARK: - Initial Selection

    private func selectFirstQuestionCount() {

        questionCountPicker.selectRow(
            0,
            inComponent: 0,
            animated: false
        )

        selectQuestionCount(at: 0)
    }

    private func selectFirstDifficulty() {

        difficultyPicker.selectRow(
            0,
            inComponent: 0,
            animated: false
        )

        selectDifficulty(at: 0)
    }

    private func selectFirstCategory() {

        guard !viewModel.categories.isEmpty else {
            return
        }

        categoryPicker.selectRow(
            0,
            inComponent: 0,
            animated: false
        )

        selectCategory(at: 0)
    }
}
