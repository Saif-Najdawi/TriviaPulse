//
//  MainMenuViewController.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import UIKit

final class MainMenuViewController: UIViewController {

    // MARK: - Properties

    let viewModel: MainMenuViewModel

    let questionCountTextField = UITextField()
    let difficultyTextField = UITextField()
    let categoryTextField = UITextField()

    private(set) lazy var questionCountPicker = createPicker()
    private(set) lazy var difficultyPicker = createPicker()
    private(set) lazy var categoryPicker = createPicker()

    private let startButton = UIButton(type: .system)

    // MARK: - Init

    init(viewModel: MainMenuViewModel) {
        self.viewModel = viewModel

        super.init(
            nibName: nil,
            bundle: nil
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupPickers()
        bindViewModel()

        viewModel.fetchCategories()
    }

    // MARK: - Binding

    private func bindViewModel() {

        viewModel.onCategoriesLoaded = { [weak self] in
            self?.categoryPicker.reloadAllComponents()
        }

        viewModel.onValidationFailed = { [weak self] message in
            self?.showToast(message: message)
        }

        viewModel.onError = { [weak self] message in
            self?.showAlert(
                title: "Error",
                message: message
            )
        }
    }

    // MARK: - UI Setup

    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Trivia Quiz"

        let titleLabel = createTitleLabel(
            text: "Trivia Quiz"
        )

        let questionLabel = createLabel(
            text: "Number of Questions"
        )

        let difficultyLabel = createLabel(
            text: "Difficulty"
        )

        let categoryLabel = createLabel(
            text: "Category"
        )

        configureTextField(
            questionCountTextField,
            placeholder: "Select Number of Questions"
        )

        configureTextField(
            difficultyTextField,
            placeholder: "Select Difficulty"
        )

        configureTextField(
            categoryTextField,
            placeholder: "Select Category"
        )

        configureStartButton()

        [
            titleLabel,
            questionLabel,
            questionCountTextField,
            difficultyLabel,
            difficultyTextField,
            categoryLabel,
            categoryTextField,
            startButton
        ].forEach {
            view.addSubview($0)
        }

        setupConstraints(
            titleLabel: titleLabel,
            questionCountLabel: questionLabel,
            difficultyLabel: difficultyLabel,
            categoryLabel: categoryLabel
        )
    }

    private func configureStartButton() {
        startButton.setTitle(
            "Start Quiz",
            for: .normal
        )

        startButton.titleLabel?.font =
            .boldSystemFont(ofSize: 18)

        startButton.backgroundColor = .systemBlue

        startButton.setTitleColor(
            .white,
            for: .normal
        )

        startButton.layer.cornerRadius = 12

        startButton.addTarget(
            self,
            action: #selector(startQuiz),
            for: .touchUpInside
        )

        startButton.translatesAutoresizingMaskIntoConstraints = false
    }

    private func createTitleLabel(
        text: String
    ) -> UILabel {

        let label = UILabel()

        label.text = text
        label.font = .boldSystemFont(ofSize: 32)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        return label
    }

    private func createLabel(
        text: String
    ) -> UILabel {

        let label = UILabel()

        label.text = text
        label.font = .systemFont(ofSize: 16)
        label.translatesAutoresizingMaskIntoConstraints = false

        return label
    }

    private func configureTextField(
        _ textField: UITextField,
        placeholder: String
    ) {

        textField.placeholder = placeholder
        textField.borderStyle = .roundedRect

        textField.inputAccessoryView = createToolbar()

        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.delegate = self
    }

    private func createToolbar() -> UIToolbar {

        let toolbar = UIToolbar()

        toolbar.sizeToFit()

        toolbar.setItems(
            [
                UIBarButtonItem(
                    title: "Done",
                    style: .plain,
                    target: self,
                    action: #selector(dismissPicker)
                )
            ],
            animated: true
        )

        return toolbar
    }

    private func setupConstraints(
        titleLabel: UILabel,
        questionCountLabel: UILabel,
        difficultyLabel: UILabel,
        categoryLabel: UILabel
    ) {

        NSLayoutConstraint.activate([

            titleLabel.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 150
            ),

            titleLabel.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),

            questionCountLabel.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 40
            ),

            questionCountLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),

            questionCountLabel.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),

            questionCountTextField.topAnchor.constraint(
                equalTo: questionCountLabel.bottomAnchor,
                constant: 10
            ),

            questionCountTextField.leadingAnchor.constraint(
                equalTo: questionCountLabel.leadingAnchor
            ),

            questionCountTextField.trailingAnchor.constraint(
                equalTo: questionCountLabel.trailingAnchor
            ),

            difficultyLabel.topAnchor.constraint(
                equalTo: questionCountTextField.bottomAnchor,
                constant: 20
            ),

            difficultyLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),

            difficultyLabel.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),

            difficultyTextField.topAnchor.constraint(
                equalTo: difficultyLabel.bottomAnchor,
                constant: 10
            ),

            difficultyTextField.leadingAnchor.constraint(
                equalTo: difficultyLabel.leadingAnchor
            ),

            difficultyTextField.trailingAnchor.constraint(
                equalTo: difficultyLabel.trailingAnchor
            ),

            categoryLabel.topAnchor.constraint(
                equalTo: difficultyTextField.bottomAnchor,
                constant: 20
            ),

            categoryLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),

            categoryLabel.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),

            categoryTextField.topAnchor.constraint(
                equalTo: categoryLabel.bottomAnchor,
                constant: 10
            ),

            categoryTextField.leadingAnchor.constraint(
                equalTo: categoryLabel.leadingAnchor
            ),

            categoryTextField.trailingAnchor.constraint(
                equalTo: categoryLabel.trailingAnchor
            ),

            startButton.topAnchor.constraint(
                equalTo: categoryTextField.bottomAnchor,
                constant: 40
            ),

            startButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),

            startButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            )
        ])
    }

    // MARK: - Pickers

    private func setupPickers() {
        questionCountTextField.inputView = questionCountPicker
        difficultyTextField.inputView = difficultyPicker
        categoryTextField.inputView = categoryPicker
    }

    private func createPicker() -> UIPickerView {

        let picker = UIPickerView()

        picker.delegate = self
        picker.dataSource = self

        return picker
    }

    // MARK: - Actions

    @objc
    private func dismissPicker() {
        view.endEditing(true)
    }

    @objc
    private func startQuiz() {
        viewModel.startQuiz()
    }

    // MARK: - Feedback

    private func showToast(message: String) {

        let toast = UILabel()

        toast.text = message
        toast.numberOfLines = 0
        toast.lineBreakMode = .byWordWrapping
        toast.textAlignment = .center
        toast.backgroundColor = .systemGray5

        toast.layer.cornerRadius = 15
        toast.clipsToBounds = true
        toast.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(toast)

        NSLayoutConstraint.activate([

            toast.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),

            toast.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -20
            ),

            toast.widthAnchor.constraint(
                equalToConstant: 250
            ),

            toast.heightAnchor.constraint(
                equalToConstant: 40
            )
        ])

        UIView.animate(
            withDuration: 2,
            animations: {
                toast.alpha = 0
            }
        ) { _ in
            toast.removeFromSuperview()
        }
    }

    private func showAlert(
        title: String,
        message: String
    ) {

        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "OK",
                style: .default
            )
        )

        present(
            alert,
            animated: true
        )
    }
}
