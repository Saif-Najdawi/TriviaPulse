//
//  QuizViewController.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import UIKit

final class QuizViewController: UIViewController {

    // MARK: - Properties
    
    private let viewModel: QuizViewModel

    private let questionLabel = UILabel()
    private let answerButtonsStack = UIStackView()
    private let timerLabel = UILabel()

    private var isAnswerLocked = false
    // MARK: - Init
    
    init(viewModel: QuizViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }


    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }



    // MARK: - View Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        bindViewModel()
        viewModel.fetchQuestions()
    }

    // MARK: - Bind ViewModel
    
    private func bindViewModel() {

        bindQuestions()
        bindTimer()
        bindErrors()
    }
    
    private func bindQuestions() {

        viewModel.onQuestionsLoaded = { [weak self] in
            self?.showCurrentQuestion()
        }

        viewModel.onQuestionChanged = { [weak self] in
            self?.showCurrentQuestion()
        }
    }
    
    private func bindTimer() {

        viewModel.onTimerChanged = { [weak self] remaining in

            self?.updateTimer(
                remaining
            )
        }
    }
    
    private func bindErrors() {

        viewModel.onError = { [weak self] error in
            
               self?.showError(error)
           }
    }
    
    private func showError(
        _ error: Error
    ) {

        let alert = UIAlertController(
            title: "Error",
            message: error.localizedDescription,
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
    
    private func updateTimer(
        _ remaining: Int
    ) {

        timerLabel.text = "Time: \(remaining)s"

        timerLabel.textColor =
            remaining <= 5
            ? .systemRed
            : .label
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {

        navigationItem.hidesBackButton = true
        view.backgroundColor = .systemBackground
        title = "Quiz"
        
        configureTimerLabel()
        configureQuestionLabel()
        configureAnswerStack()
        configureLayout()
    }

    private func configureTimerLabel() {

        timerLabel.textColor = .systemRed

        timerLabel.font =
        UIFont.systemFont(
            ofSize: 18,
            weight: .bold
        )

        timerLabel.textAlignment = .center

        timerLabel.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func configureQuestionLabel() {

        questionLabel.textColor = .label

        questionLabel.font =
        UIFont.systemFont(
            ofSize: 24,
            weight: .semibold
        )

        questionLabel.numberOfLines = 0

        questionLabel.textAlignment = .center

        questionLabel.translatesAutoresizingMaskIntoConstraints = false
    }



    private func configureAnswerStack() {

        answerButtonsStack.axis = .vertical
        answerButtonsStack.spacing = 16
        
        answerButtonsStack.alignment = .fill
        answerButtonsStack.distribution = .fill
        answerButtonsStack.translatesAutoresizingMaskIntoConstraints = false
        
    }
    
    private func configureLayout() {

        let stackView = UIStackView(
            arrangedSubviews: [
                timerLabel,
                questionLabel,
                answerButtonsStack
            ]
        )

        stackView.axis = .vertical
        stackView.spacing = 24
        stackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stackView)

        NSLayoutConstraint.activate([

            questionLabel.heightAnchor.constraint(
                equalToConstant: 150
            ),

            stackView.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),

            stackView.centerYAnchor.constraint(
                equalTo: view.centerYAnchor
            ),

            stackView.widthAnchor.constraint(
                equalTo: view.widthAnchor,
                multiplier: 0.8
            )
        ])
    }

    // MARK: - Display Question
    
    private func showCurrentQuestion() {

        
        guard let question = viewModel.currentQuestion else {
            return
        }
        
        display(with: question)
        
        isAnswerLocked = false

        viewModel.startTimer()
    }

    private func display(
        with question: TriviaQuestion
    ) {

        questionLabel.text = HTMLDecoder.decode(question.question)

        configureAnswerButtons(for: question)
    }
    
    //MARK: - Answers Buttons
    
    private func configureAnswerButtons(for question: TriviaQuestion) {

        removeAnswerButtons()
        
        let answers = shuffledAnswers(for: question)

        answers.forEach {
            answerButtonsStack.addArrangedSubview(
                makeAnswerButton(title: $0)
            )
        }
    }
    
    private func removeAnswerButtons() {

        answerButtonsStack.arrangedSubviews.forEach {
            $0.removeFromSuperview()
        }
    }
    
    private func shuffledAnswers(
        for question: TriviaQuestion
    ) -> [String] {

        var answers = question.incorrectAnswers
        answers.append(question.correctAnswer)

        return answers.shuffled()
    }
    
    
    private func makeAnswerButton(
        title: String
    ) -> UIButton {

        let button = UIButton(type: .system)

        var configuration = UIButton.Configuration.filled()
        configuration.title = HTMLDecoder.decode(title)
        configuration.baseBackgroundColor = .systemBlue
        configuration.baseForegroundColor = .white
        configuration.cornerStyle = .medium
        configuration.contentInsets = NSDirectionalEdgeInsets(
            top: 16,
            leading: 12,
            bottom: 16,
            trailing: 12
        )

        button.configuration = configuration
        button.titleLabel?.numberOfLines = 0
        button.titleLabel?.textAlignment = .center
        button.addTarget(
            self,
            action: #selector(answerSelected(_:)),
            for: .touchUpInside )

        return button
    }


    // MARK: - Answer Handling
    @objc
    private func answerSelected(
        _ sender: UIButton
    ) {

        
        guard !isAnswerLocked,
            let selectedAnswer = sender.configuration?.title,
            let question = viewModel.currentQuestion
        else {
            return
        }
        
        isAnswerLocked = true
        
        let correctAnswer = HTMLDecoder.decode(question.correctAnswer)
        
        showAnswerFeedback(
            selectedButton: sender,
            correctAnswer: correctAnswer
        )

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.8
        ) { [weak self] in

            self?.viewModel.selectAnswer(selectedAnswer)
        }
    }
    
    
    private func showAnswerFeedback(
        selectedButton: UIButton,
        correctAnswer: String
    ) {

        let buttons = answerButtonsStack.arrangedSubviews
            .compactMap { $0 as? UIButton }

        for button in buttons {

            guard var configuration = button.configuration else {
                continue
            }

            let title = configuration.title ?? ""

            if title == correctAnswer {

                configuration.baseBackgroundColor = .systemGreen
            }

            else if button == selectedButton {

                configuration.baseBackgroundColor = .systemRed
            }

            button.configuration = configuration
        }
    }
}
