import UIKit

final class TimetableViewController: UIViewController {

    private let weekdayControl = UISegmentedControl(items: Weekday.allCases.map { $0.title })
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let addButton = UIButton(type: .system)

    private var selectedWeekday: Weekday = .monday
    private var classes: [ClassSchedule] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "시간표"
        view.backgroundColor = AppTheme.background

        setupNavigationBar()
        setupWeekdayControl()
        setupTableView()
        setupAddButton()
        setupLayout()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }

    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
    }

    private func setupWeekdayControl() {
        weekdayControl.selectedSegmentIndex = selectedWeekday.rawValue
        weekdayControl.addTarget(self, action: #selector(weekdayChanged), for: .valueChanged)
        weekdayControl.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupTableView() {
        tableView.register(ClassCell.self, forCellReuseIdentifier: ClassCell.identifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = AppTheme.background
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 130
        tableView.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupAddButton() {
        addButton.setTitle("+ 수업 추가", for: .normal)
        AppTheme.primaryButton(addButton)
        addButton.addTarget(self, action: #selector(addClass), for: .touchUpInside)
        addButton.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupLayout() {
        view.addSubview(weekdayControl)
        view.addSubview(tableView)
        view.addSubview(addButton)

        NSLayoutConstraint.activate([
            weekdayControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            weekdayControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            weekdayControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            tableView.topAnchor.constraint(equalTo: weekdayControl.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: addButton.topAnchor, constant: -12),

            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12)
        ])
    }

    private func reloadData() {
        classes = LocalStorageManager.shared.classes(for: selectedWeekday)
        tableView.reloadData()
        updateEmptyState()
    }

    private func updateEmptyState() {
        if classes.isEmpty {
            tableView.backgroundView = makeEmptyStateView(
                iconName: "calendar.badge.plus",
                title: "\(selectedWeekday.fullTitle)에 등록된 수업이 없습니다.",
                description: "+ 수업 추가 버튼을 눌러 시간표를 만들어보세요."
            )
        } else {
            tableView.backgroundView = nil
        }
    }

    private func makeEmptyStateView(
        iconName: String,
        title: String,
        description: String
    ) -> UIView {
        let container = UIView(frame: tableView.bounds)

        let icon = UIImageView(image: UIImage(systemName: iconName))
        icon.tintColor = AppTheme.primary
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .boldSystemFont(ofSize: 17)
        titleLabel.textColor = AppTheme.text
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        let descriptionLabel = UILabel()
        descriptionLabel.text = description
        descriptionLabel.font = .systemFont(ofSize: 14)
        descriptionLabel.textColor = AppTheme.subText
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [
            icon,
            titleLabel,
            descriptionLabel
        ])
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(stack)

        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 56),
            icon.heightAnchor.constraint(equalToConstant: 56),

            stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: -40),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: container.leadingAnchor, constant: 30),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -30)
        ])

        return container
    }

    @objc private func weekdayChanged() {
        selectedWeekday = Weekday(rawValue: weekdayControl.selectedSegmentIndex) ?? .monday
        reloadData()
    }

    @objc private func addClass() {
        let addClassVC = AddClassViewController()
        navigationController?.pushViewController(addClassVC, animated: true)
    }
}

extension TimetableViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return classes.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ClassCell.identifier,
            for: indexPath
        ) as? ClassCell else {
            return UITableViewCell()
        }

        cell.configure(with: classes[indexPath.row])
        return cell
    }

    func tableView(
        _ tableView: UITableView,
        titleForHeaderInSection section: Int
    ) -> String? {
        return classes.isEmpty ? nil : "\(selectedWeekday.fullTitle) 수업"
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)

        let selectedClass = classes[indexPath.row]
        let editClassVC = AddClassViewController(classSchedule: selectedClass)
        navigationController?.pushViewController(editClassVC, animated: true)
    }

    func tableView(
        _ tableView: UITableView,
        canEditRowAt indexPath: IndexPath
    ) -> Bool {
        return true
    }

    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        if editingStyle == .delete {
            let item = classes[indexPath.row]
            LocalStorageManager.shared.deleteClass(id: item.id)
            reloadData()
        }
    }
}
