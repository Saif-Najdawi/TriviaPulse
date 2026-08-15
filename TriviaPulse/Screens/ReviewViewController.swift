//
//  ReviewViewController.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import UIKit

final class ReviewViewController: UIViewController {
    
    //MARK: - Properties
    
    private let viewModel: ReviewViewModel

    private let tableView = UITableView()
    private let scoreLabel = UILabel()
    private let playAgainButton = UIButton(type: .system)
    
    private let onPlayAgain: () -> Void

    //MARK: - Init
    
    init(viewModel: ReviewViewModel , onPlayAgain: @escaping () -> Void) {
        
        self.viewModel = viewModel
        self.onPlayAgain = onPlayAgain
        
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.hidesBackButton = true

        setupUI()
        configureView()
    }
    //MARK: - Configuration
    
    private func configureView() {
        scoreLabel.text = viewModel.scoreText
        scoreLabel.textColor = viewModel.scoreColor
        setupTableHeader()
    }
    
    //MARK: - UI Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Review"

        setupScoreLabel()
        setupTableView()
        setupPlayAgainButton()
        setupLayout()
    }

    private func setupScoreLabel() {
        scoreLabel.textAlignment = .center
        scoreLabel.font = .systemFont(ofSize: 24, weight: .bold)
    }

    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        
        tableView.register(
            ReviewCell.self,
            forCellReuseIdentifier: ReviewCell.identifier
        )
        tableView.separatorStyle = .singleLine
        tableView.tableFooterView = UIView()
    }

    private func setupPlayAgainButton() {
        playAgainButton.setTitle("Play Again", for: .normal)
        playAgainButton.addTarget(
            self,
            action: #selector(playAgain),
            for: .touchUpInside
        )
    }
    
    private func setupTableHeader() {

        let headerLabel = UILabel()

        headerLabel.textAlignment = .center
        headerLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        headerLabel.text = "⏳ Total Time: \(viewModel.formattedTotalTime)"
        headerLabel.frame.size.height = 50

        tableView.tableHeaderView = headerLabel
    }

    private func setupLayout() {

        let stackView = UIStackView(
            arrangedSubviews: [
                scoreLabel,
                tableView,
                playAgainButton
            ]
        )

        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stackView)

        NSLayoutConstraint.activate([

            stackView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor
            ),

            stackView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 16
            ),

            stackView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -16
            ),

            stackView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            ),

            tableView.heightAnchor.constraint(
                equalTo: view.heightAnchor,
                multiplier: 0.7
            ),

            playAgainButton.heightAnchor.constraint(
                equalToConstant: 50
            )
        ])
    }
    
    //MARK: - Actions
    
    @objc
    private func playAgain() {
        transitionToMainMenu()
        onPlayAgain()
    }
    
    private func transitionToMainMenu() {
        UIView.transition(
            with: navigationController?.view ?? view,
            duration: 0.25,
            options: .transitionCrossDissolve,
            animations: {
                self.onPlayAgain()
            }
        )
    }
}

//MARK: - Extensions

extension ReviewViewController: UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        viewModel.numberOfQuestions
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ReviewCell.identifier,
            for: indexPath
        ) as? ReviewCell else {

            return UITableViewCell()
        }

        let item = viewModel.reviewItem(at: indexPath.row)

        cell.configure(with: item)

        return cell
    }
}

extension ReviewViewController: UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )
    }
}
