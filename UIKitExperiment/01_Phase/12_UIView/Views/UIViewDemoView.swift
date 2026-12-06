//
//  UIViewDemoView.swift
//  UIKitExperiment
//
//  Created by Vijay Thakur on 06/12/26.
//

import UIKit

final class UIViewDemoView: UIView {

    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "UIView Demonstration"
        label.font = .preferredFont(forTextStyle: .title1)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    let movingView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemTeal
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    let badgeView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemOrange
        view.layer.cornerRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false

        let badgeLabel = UILabel()
        badgeLabel.text = "Subview"
        badgeLabel.textColor = .white
        badgeLabel.font = .preferredFont(forTextStyle: .caption1)
        badgeLabel.textAlignment = .center
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(badgeLabel)

        NSLayoutConstraint.activate([
            badgeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            badgeLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            badgeLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            badgeLabel.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4)
        ])

        return view
    }()

    let toggleSubviewButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Add / Remove Badge"
        configuration.cornerStyle = .large

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    let moveButton: UIButton = {
        var configuration = UIButton.Configuration.tinted()
        configuration.title = "Move / Reset"
        configuration.cornerStyle = .large

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    let fadeButton: UIButton = {
        var configuration = UIButton.Configuration.tinted()
        configuration.title = "Fade Moving View"
        configuration.cornerStyle = .large

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    let statusTextView: UITextView = {
        let textView = UITextView()
        textView.isEditable = false
        textView.isScrollEnabled = true
        textView.font = .preferredFont(forTextStyle: .body)
        textView.backgroundColor = .tertiarySystemBackground
        textView.layer.cornerRadius = 12
        textView.textContainerInset = UIEdgeInsets(
            top: 16,
            left: 16,
            bottom: 16,
            right: 16
        )
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureView()
    }

    private func configureView() {
        backgroundColor = .systemBackground

        [
            titleLabel,
            containerView,
            toggleSubviewButton,
            moveButton,
            fadeButton,
            statusTextView
        ].forEach(addSubview)

        containerView.addSubview(movingView)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(
                equalTo: safeAreaLayoutGuide.topAnchor,
                constant: 24
            ),
            titleLabel.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: 20
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -20
            ),

            containerView.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 24
            ),
            containerView.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: 20
            ),
            containerView.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -20
            ),
            containerView.heightAnchor.constraint(equalToConstant: 220),

            movingView.leadingAnchor.constraint(
                equalTo: containerView.leadingAnchor,
                constant: 24
            ),
            movingView.topAnchor.constraint(
                equalTo: containerView.topAnchor,
                constant: 24
            ),
            movingView.widthAnchor.constraint(equalToConstant: 110),
            movingView.heightAnchor.constraint(equalToConstant: 110),

            toggleSubviewButton.topAnchor.constraint(
                equalTo: containerView.bottomAnchor,
                constant: 20
            ),
            toggleSubviewButton.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: 20
            ),

            moveButton.topAnchor.constraint(
                equalTo: toggleSubviewButton.topAnchor
            ),
            moveButton.leadingAnchor.constraint(
                equalTo: toggleSubviewButton.trailingAnchor,
                constant: 12
            ),
            moveButton.trailingAnchor.constraint(
                lessThanOrEqualTo: trailingAnchor,
                constant: -20
            ),

            fadeButton.topAnchor.constraint(
                equalTo: toggleSubviewButton.bottomAnchor,
                constant: 12
            ),
            fadeButton.centerXAnchor.constraint(equalTo: centerXAnchor),

            statusTextView.topAnchor.constraint(
                equalTo: fadeButton.bottomAnchor,
                constant: 20
            ),
            statusTextView.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: 20
            ),
            statusTextView.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -20
            ),
            statusTextView.bottomAnchor.constraint(
                equalTo: safeAreaLayoutGuide.bottomAnchor,
                constant: -20
            )
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        containerView.layer.cornerRadius = 16
        movingView.layer.cornerRadius = 12
    }
}

