//
//  UIViewDemoViewController.swift
//  UIKitExperiment
//
//  Created by Vijay Thakur on 06/12/26.
//

import UIKit

final class UIViewDemoViewController: UIViewController {

    private let demoView = UIViewDemoView()
    private var isBadgeAttached = false
    private var isMoved = false

    override func loadView() {
        view = demoView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIView"
        configureActions()
        updateStatus()
    }

    private func configureActions() {
        demoView.toggleSubviewButton.addTarget(
            self,
            action: #selector(toggleBadge),
            for: .touchUpInside
        )

        demoView.moveButton.addTarget(
            self,
            action: #selector(moveMovingView),
            for: .touchUpInside
        )

        demoView.fadeButton.addTarget(
            self,
            action: #selector(toggleFade),
            for: .touchUpInside
        )
    }

    @objc private func toggleBadge() {
        if isBadgeAttached {
            demoView.badgeView.removeFromSuperview()
        } else {
            demoView.containerView.addSubview(demoView.badgeView)

            NSLayoutConstraint.activate([
                demoView.badgeView.trailingAnchor.constraint(
                    equalTo: demoView.containerView.trailingAnchor,
                    constant: -16
                ),
                demoView.badgeView.bottomAnchor.constraint(
                    equalTo: demoView.containerView.bottomAnchor,
                    constant: -16
                )
            ])
        }

        isBadgeAttached.toggle()
        updateStatus()
    }

    @objc private func moveMovingView() {
        isMoved.toggle()

        UIView.animate(withDuration: 0.25) {
            if self.isMoved {
                self.demoView.movingView.transform = CGAffineTransform(
                    translationX: 140,
                    y: 40
                )
            } else {
                self.demoView.movingView.transform = .identity
            }
        } completion: { _ in
            self.updateStatus()
        }
    }

    @objc private func toggleFade() {
        UIView.animate(withDuration: 0.25) {
            self.demoView.movingView.alpha =
                self.demoView.movingView.alpha == 1 ? 0.25 : 1
        } completion: { _ in
            self.updateStatus()
        }
    }

    private func updateStatus() {
        let containerFrame = demoView.containerView.frame
        let containerBounds = demoView.containerView.bounds
        let movingFrame = demoView.movingView.frame
        let movingTransform = demoView.movingView.transform

        let badgeState = isBadgeAttached
            ? "Badge attached as a containerView subview"
            : "Badge removed from the hierarchy"

        demoView.statusTextView.text = """
        \(badgeState)

        containerView.frame:
        \(String(format: "%.1f, %.1f, %.1f, %.1f",
                  containerFrame.minX,
                  containerFrame.minY,
                  containerFrame.width,
                  containerFrame.height))

        containerView.bounds:
        \(String(format: "%.1f, %.1f, %.1f, %.1f",
                  containerBounds.minX,
                  containerBounds.minY,
                  containerBounds.width,
                  containerBounds.height))

        movingView.frame:
        \(String(format: "%.1f, %.1f, %.1f, %.1f",
                  movingFrame.minX,
                  movingFrame.minY,
                  movingFrame.width,
                  movingFrame.height))

        movingView.alpha: \(String(format: "%.2f",
                                   demoView.movingView.alpha))
        movingView.transform: \(movingTransform)

        Direct subviews:
        \(demoView.containerView.subviews.map { type(of: $0) })
        """
    }
}

