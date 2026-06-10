//
//  HomeViewController.swift
//  MyTimetable
//
//  Created by Jang on 6/9/26.
//

import UIKit

final class HomeViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "MyTimetable"
        view.backgroundColor = AppTheme.background
        setupNavigationBar()
        setupLayout()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        renderHome()
    }

    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "calendar"),
            style: .plain,
            target: self,
            action: #selector(moveToTimetable)
        )
    }

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        contentStack.axis = .vertical
        contentStack.spacing = 18

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -30),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }

    private func renderHome() {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        contentStack.addArrangedSubview(makeDateHeader())
        contentStack.addArrangedSubview(makeTodayClassCard())
        contentStack.addArrangedSubview(makeAssignmentCard())
        contentStack.addArrangedSubview(makeQuickMenuTitle())
        contentStack.addArrangedSubview(makeQuickMenu())
    }

    private func makeDateHeader() -> UIView {
        let card = UIView()
        card.backgroundColor = AppTheme.primary.withAlphaComponent(0.12)
        card.layer.cornerRadius = 18
        card.translatesAutoresizingMaskIntoConstraints = false

        let iconView = makeCircleIcon(systemName: "calendar", color: AppTheme.primary, size: 44)

        let titleLabel = UILabel()
        titleLabel.text = "오늘의 일정"
        titleLabel.font = .boldSystemFont(ofSize: 18)
        titleLabel.textColor = AppTheme.text

        let dateLabel = UILabel()
        dateLabel.text = DateManager.fullDateText(Date())
        dateLabel.font = .systemFont(ofSize: 15)
        dateLabel.textColor = AppTheme.subText

        let textStack = UIStackView(arrangedSubviews: [titleLabel, dateLabel])
        textStack.axis = .vertical
        textStack.spacing = 4

        let stack = UIStackView(arrangedSubviews: [iconView, textStack])
        stack.axis = .horizontal
        stack.spacing = 14
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])

        return card
    }

    private func makeTodayClassCard() -> UIView {
        let (card, stack) = makeBaseCard()

        stack.addArrangedSubview(makeSectionHeader(
            iconName: "book.closed.fill",
            title: "오늘의 수업",
            color: AppTheme.primary
        ))

        let todayClasses = LocalStorageManager.shared.classes(for: Weekday.today())

        if todayClasses.isEmpty {
            stack.addArrangedSubview(makeEmptyState(
                iconName: "calendar.badge.plus",
                title: "등록된 수업이 없습니다.",
                description: "+ 수업 추가 버튼을 눌러 시간표를 만들어보세요."
            ))
        } else {
            for classItem in todayClasses {
                stack.addArrangedSubview(makeTodayClassRow(classItem))
            }
        }

        return card
    }

    private func makeAssignmentCard() -> UIView {
        let (card, stack) = makeBaseCard()

        stack.addArrangedSubview(makeSectionHeader(
            iconName: "list.clipboard.fill",
            title: "마감 예정 과제",
            color: AppTheme.secondary
        ))

        if let assignment = LocalStorageManager.shared.nearestIncompleteAssignment() {
            stack.addArrangedSubview(makeAssignmentHighlightRow(assignment))
        } else {
            stack.addArrangedSubview(makeEmptyState(
                iconName: "checkmark.circle",
                title: "마감 예정 과제가 없습니다.",
                description: "과제 관리 화면에서 새 과제를 등록해보세요."
            ))
        }

        return card
    }

    private func makeTodayClassRow(_ item: ClassSchedule) -> UIView {
        let row = UIView()
        row.backgroundColor = AppTheme.primary.withAlphaComponent(0.08)
        row.layer.cornerRadius = 14

        let timeLabel = UILabel()
        timeLabel.text = "\(DateManager.timeText(item.startTime)) ~ \(DateManager.timeText(item.endTime))"
        timeLabel.font = .boldSystemFont(ofSize: 14)
        timeLabel.textColor = AppTheme.primary

        let classLabel = UILabel()
        classLabel.text = item.className
        classLabel.font = .boldSystemFont(ofSize: 18)
        classLabel.textColor = AppTheme.text

        let locationLabel = UILabel()
        locationLabel.text = "📍 \(item.classroom)"
        locationLabel.font = .systemFont(ofSize: 14)
        locationLabel.textColor = AppTheme.subText

        let textStack = UIStackView(arrangedSubviews: [timeLabel, classLabel, locationLabel])
        textStack.axis = .vertical
        textStack.spacing = 5
        textStack.translatesAutoresizingMaskIntoConstraints = false

        row.addSubview(textStack)

        NSLayoutConstraint.activate([
            textStack.topAnchor.constraint(equalTo: row.topAnchor, constant: 14),
            textStack.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 14),
            textStack.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -14),
            textStack.bottomAnchor.constraint(equalTo: row.bottomAnchor, constant: -14)
        ])

        return row
    }

    private func makeAssignmentHighlightRow(_ item: Assignment) -> UIView {
        let row = UIView()
        row.backgroundColor = AppTheme.secondary.withAlphaComponent(0.08)
        row.layer.cornerRadius = 14

        let titleLabel = UILabel()
        titleLabel.text = item.title
        titleLabel.font = .boldSystemFont(ofSize: 18)
        titleLabel.textColor = AppTheme.text

        let subjectLabel = UILabel()
        subjectLabel.text = "📘 \(item.subjectName)"
        subjectLabel.font = .systemFont(ofSize: 14)
        subjectLabel.textColor = AppTheme.secondary

        let dateLabel = UILabel()
        dateLabel.text = "마감일: \(DateManager.dateText(item.dueDate))"
        dateLabel.font = .systemFont(ofSize: 14)
        dateLabel.textColor = AppTheme.subText

        let stack = UIStackView(arrangedSubviews: [titleLabel, subjectLabel, dateLabel])
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false

        row.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: row.topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: row.bottomAnchor, constant: -14)
        ])

        return row
    }

    private func makeQuickMenuTitle() -> UILabel {
        let label = UILabel()
        label.text = "빠른 메뉴"
        label.font = .boldSystemFont(ofSize: 22)
        label.textColor = AppTheme.text
        return label
    }

    private func makeQuickMenu() -> UIView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.distribution = .fillEqually

        let timetableButton = makeMenuButton(title: "시간표 보기", iconName: "calendar")
        timetableButton.addTarget(self, action: #selector(moveToTimetable), for: .touchUpInside)

        let assignmentButton = makeMenuButton(title: "과제 관리", iconName: "checklist")
        assignmentButton.addTarget(self, action: #selector(moveToAssignment), for: .touchUpInside)

        stack.addArrangedSubview(timetableButton)
        stack.addArrangedSubview(assignmentButton)

        return stack
    }

    private func makeMenuButton(title: String, iconName: String) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.image = UIImage(systemName: iconName)
        config.imagePadding = 8
        config.baseBackgroundColor = AppTheme.primary.withAlphaComponent(0.12)
        config.baseForegroundColor = AppTheme.primary
        config.cornerStyle = .large

        let button = UIButton(configuration: config)
        button.heightAnchor.constraint(equalToConstant: 58).isActive = true
        return button
    }

    private func makeBaseCard() -> (UIView, UIStackView) {
        let card = UIView()
        AppTheme.roundedCard(card)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])

        return (card, stack)
    }

    private func makeSectionHeader(iconName: String, title: String, color: UIColor) -> UIView {
        let iconView = makeCircleIcon(systemName: iconName, color: color, size: 36)

        let label = UILabel()
        label.text = title
        label.font = .boldSystemFont(ofSize: 22)
        label.textColor = AppTheme.text

        let stack = UIStackView(arrangedSubviews: [iconView, label])
        stack.axis = .horizontal
        stack.spacing = 10
        stack.alignment = .center

        return stack
    }

    private func makeEmptyState(iconName: String, title: String, description: String) -> UIView {
        let icon = UIImageView(image: UIImage(systemName: iconName))
        icon.tintColor = AppTheme.primary
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .boldSystemFont(ofSize: 17)
        titleLabel.textColor = AppTheme.text
        titleLabel.textAlignment = .center

        let descriptionLabel = UILabel()
        descriptionLabel.text = description
        descriptionLabel.font = .systemFont(ofSize: 14)
        descriptionLabel.textColor = AppTheme.subText
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [icon, titleLabel, descriptionLabel])
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .center

        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 48),
            icon.heightAnchor.constraint(equalToConstant: 48)
        ])

        return stack
    }

    private func makeCircleIcon(systemName: String, color: UIColor, size: CGFloat) -> UIView {
        let container = UIView()
        container.backgroundColor = color.withAlphaComponent(0.12)
        container.layer.cornerRadius = size / 2
        container.translatesAutoresizingMaskIntoConstraints = false

        let imageView = UIImageView(image: UIImage(systemName: systemName))
        imageView.tintColor = color
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(imageView)

        NSLayoutConstraint.activate([
            container.widthAnchor.constraint(equalToConstant: size),
            container.heightAnchor.constraint(equalToConstant: size),

            imageView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: size * 0.5),
            imageView.heightAnchor.constraint(equalToConstant: size * 0.5)
        ])

        return container
    }

    @objc private func moveToTimetable() {
        tabBarController?.selectedIndex = 1
    }

    @objc private func moveToAssignment() {
        tabBarController?.selectedIndex = 2
    }
}
