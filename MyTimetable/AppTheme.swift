//
//  AppTheme.swift
//  MyTimetable
//
//  Created by Jang on 6/9/26.
//

import UIKit

enum AppTheme {
    static let primary = UIColor.systemBlue
    static let secondary = UIColor.systemIndigo
    static let background = UIColor.systemGroupedBackground
    static let card = UIColor.systemBackground
    static let text = UIColor.label
    static let subText = UIColor.secondaryLabel
    static let border = UIColor.systemGray5

    static func roundedCard(_ view: UIView, cornerRadius: CGFloat = 18) {
        view.backgroundColor = card
        view.layer.cornerRadius = cornerRadius
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.08
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 10
    }

    static func primaryButton(_ button: UIButton) {
        button.backgroundColor = primary
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .boldSystemFont(ofSize: 17)
        button.layer.cornerRadius = 14
        button.heightAnchor.constraint(equalToConstant: 52).isActive = true
    }
}
