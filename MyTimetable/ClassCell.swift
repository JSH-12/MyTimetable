//
//  ClassCell.swift
//  MyTimetable
//
//  Created by Jang on 6/9/26.
//

import UIKit

final class ClassCell: UITableViewCell {

    static let identifier = "ClassCell"

    private let containerView = UIView()
    private let iconContainerView = UIView()
    private let iconImageView = UIImageView()

    private let timeLabel = UILabel()
    private let classNameLabel = UILabel()
    private let classroomLabel = UILabel()
    private let professorLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    private func setupCell() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        setupContainer()
        setupIcon()
        setupLabels()
        setupLayout()
    }

    private func setupContainer() {
        containerView.backgroundColor = AppTheme.card
        containerView.layer.cornerRadius = 18
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.06
        containerView.layer.shadowOffset = CGSize(width: 0, height: 4)
        containerView.layer.shadowRadius = 8
        containerView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(containerView)
    }

    private func setupIcon() {
        iconContainerView.backgroundColor = AppTheme.primary.withAlphaComponent(0.12)
        iconContainerView.layer.cornerRadius = 24
        iconContainerView.translatesAutoresizingMaskIntoConstraints = false

        iconImageView.image = UIImage(systemName: "book.closed.fill")
        iconImageView.tintColor = AppTheme.primary
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false

        iconContainerView.addSubview(iconImageView)
    }

    private func setupLabels() {
        timeLabel.font = .boldSystemFont(ofSize: 15)
        timeLabel.textColor = AppTheme.primary

        classNameLabel.font = .boldSystemFont(ofSize: 21)
        classNameLabel.textColor = AppTheme.text
        classNameLabel.numberOfLines = 1

        classroomLabel.font = .systemFont(ofSize: 15)
        classroomLabel.textColor = AppTheme.subText

        professorLabel.font = .systemFont(ofSize: 15)
        professorLabel.textColor = AppTheme.subText
    }

    private func setupLayout() {
        let textStack = UIStackView(arrangedSubviews: [
            timeLabel,
            classNameLabel,
            classroomLabel,
            professorLabel
        ])
        textStack.axis = .vertical
        textStack.spacing = 7
        textStack.translatesAutoresizingMaskIntoConstraints = false

        let horizontalStack = UIStackView(arrangedSubviews: [
            iconContainerView,
            textStack
        ])
        horizontalStack.axis = .horizontal
        horizontalStack.spacing = 14
        horizontalStack.alignment = .top
        horizontalStack.translatesAutoresizingMaskIntoConstraints = false

        containerView.addSubview(horizontalStack)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),

            iconContainerView.widthAnchor.constraint(equalToConstant: 48),
            iconContainerView.heightAnchor.constraint(equalToConstant: 48),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainerView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainerView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),

            horizontalStack.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 18),
            horizontalStack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 18),
            horizontalStack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -18),
            horizontalStack.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -18)
        ])
    }

    func configure(with item: ClassSchedule) {
        timeLabel.text = "\(DateManager.timeText(item.startTime)) ~ \(DateManager.timeText(item.endTime))"
        classNameLabel.text = item.className
        classroomLabel.text = "📍 \(item.classroom)"
        professorLabel.text = "👤 \(item.professorName) 교수"
    }
}
