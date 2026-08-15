//
//  MainMenuViewController+Picker.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import UIKit

extension MainMenuViewController: UIPickerViewDelegate, UIPickerViewDataSource {

    // MARK: - Data Source

    func numberOfComponents(
        in pickerView: UIPickerView
    ) -> Int {
        1
    }

    func pickerView(
        _ pickerView: UIPickerView,
        numberOfRowsInComponent component: Int
    ) -> Int {

        switch pickerView {

        case questionCountPicker:
            return viewModel.questionCounts.count

        case difficultyPicker:
            return viewModel.difficulties.count

        case categoryPicker:
            return viewModel.categories.count

        default:
            return 0
        }
    }

    // MARK: - Delegate

    func pickerView(
        _ pickerView: UIPickerView,
        titleForRow row: Int,
        forComponent component: Int
    ) -> String? {

        switch pickerView {

        case questionCountPicker:
            return "\(viewModel.questionCounts[row])"

        case difficultyPicker:
            return viewModel.difficulties[row]

        case categoryPicker:
            return viewModel.categories[row].name

        default:
            return nil
        }
    }

    func pickerView(
        _ pickerView: UIPickerView,
        didSelectRow row: Int,
        inComponent component: Int
    ) {

        switch pickerView {

        case questionCountPicker:
            selectQuestionCount(at: row)

        case difficultyPicker:
            selectDifficulty(at: row)

        case categoryPicker:
            selectCategory(at: row)

        default:
            break
        }
    }

    // MARK: - Selection

    func selectQuestionCount(at row: Int) {

        viewModel.selectQuestionCount(at: row)

        questionCountTextField.text =
            "\(viewModel.questionCounts[row])"
    }

    func selectDifficulty(at row: Int) {

        viewModel.selectDifficulty(at: row)

        difficultyTextField.text =
            viewModel.difficulties[row]
    }

    func selectCategory(at row: Int) {

        viewModel.selectCategory(at: row)

        categoryTextField.text =
            viewModel.categories[row].name
    }
}
