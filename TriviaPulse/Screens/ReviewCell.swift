//
//  ReviewCell.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import UIKit

final class ReviewCell: UITableViewCell {

    // MARK: - Properties

    static let identifier = "ReviewCell"

    private let questionLabel = UILabel()
    private let userAnswerLabel = UILabel()
    private let correctAnswerLabel = UILabel()
    private let timeLabel = UILabel()
    private let statusIcon = UIImageView()


    // MARK: - Init

    override init(
        style: UITableViewCell.CellStyle,
        reuseIdentifier: String?
    ) {
        super.init(
            style: style,
            reuseIdentifier: reuseIdentifier
        )

        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }


    // MARK: - Setup

    private func setupUI() {
        configureLabels()
        configureStatusIcon()
        setupLayout()
    }

    private func configureLabels() {
        questionLabel.numberOfLines = 0
        questionLabel.font = .systemFont(
            ofSize: 16,
            weight: .medium
        )

        userAnswerLabel.font = .systemFont(
            ofSize: 14
        )

        correctAnswerLabel.font = .systemFont(
            ofSize: 14
        )

        timeLabel.font = .systemFont(
            ofSize: 14
        )
    }

    private func configureStatusIcon() {
        statusIcon.contentMode = .scaleAspectFit
        statusIcon.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupLayout() {
        let stackView = UIStackView(
            arrangedSubviews: [
                questionLabel,
                userAnswerLabel,
                correctAnswerLabel,
                timeLabel
            ]
        )

        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stackView)
        contentView.addSubview(statusIcon)

        NSLayoutConstraint.activate([

            statusIcon.topAnchor.constraint(
                equalTo: contentView.topAnchor,
                constant: 8
            ),

            statusIcon.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: 16
            ),

            statusIcon.widthAnchor.constraint(
                equalToConstant: 24
            ),

            statusIcon.heightAnchor.constraint(
                equalToConstant: 24
            ),

            stackView.topAnchor.constraint(
                equalTo: contentView.topAnchor,
                constant: 8
            ),

            stackView.leadingAnchor.constraint(
                equalTo: statusIcon.trailingAnchor,
                constant: 8
            ),

            stackView.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -16
            ),

            stackView.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor,
                constant: -8
            )
        ])
    }


    // MARK: - Configuration

    func configure(with item: ReviewItem) {
        let answerColor: UIColor = item.isCorrect
            ? .systemGreen
            : .systemRed

        questionLabel.text = "Q: \(item.question)"
        questionLabel.textColor = .label

        userAnswerLabel.text =
            "Your Answer: \(item.userAnswer)"
        userAnswerLabel.textColor = answerColor

        correctAnswerLabel.text =
            "Correct Answer: \(item.correctAnswer)"
        correctAnswerLabel.textColor = .systemGreen

        timeLabel.text =
            "⏱ Time Taken: \(formattedTime(item.timeTaken))"
        timeLabel.textColor = .secondaryLabel

        configureStatusIcon(
            isCorrect: item.isCorrect,
            color: answerColor
        )
    }


    // MARK: - Helpers

    private func configureStatusIcon(
        isCorrect: Bool,
        color: UIColor
    ) {
        let imageName = isCorrect
            ? "checkmark.circle.fill"
            : "xmark.circle.fill"

        statusIcon.image = UIImage(
            systemName: imageName
        )

        statusIcon.tintColor = color
    }

    private func formattedTime(
        _ time: TimeInterval
    ) -> String {
        String(format: "%.1f", time)
    }
}
