import UIKit

final class AssignmentViewController: UIViewController {

    private let filterControl = UISegmentedControl(items: ["미완료", "완료"])
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let addButton = UIButton(type: .system)

    private var isShowingCompleted = false
    private var assignments: [Assignment] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "과제 관리"
        view.backgroundColor = AppTheme.background

        setupNavigationBar()
        setupFilter()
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

    private func setupFilter() {
        filterControl.selectedSegmentIndex = 0
        filterControl.addTarget(self, action: #selector(filterChanged), for: .valueChanged)
        filterControl.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupTableView() {
        tableView.register(AssignmentCell.self, forCellReuseIdentifier: AssignmentCell.identifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = AppTheme.background
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 140
        tableView.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupAddButton() {
        addButton.setTitle("+ 과제 추가", for: .normal)
        AppTheme.primaryButton(addButton)
        addButton.addTarget(self, action: #selector(addAssignment), for: .touchUpInside)
        addButton.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupLayout() {
        view.addSubview(filterControl)
        view.addSubview(tableView)
        view.addSubview(addButton)

        NSLayoutConstraint.activate([
            filterControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            filterControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            filterControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            tableView.topAnchor.constraint(equalTo: filterControl.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: addButton.topAnchor, constant: -12),

            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12)
        ])
    }

    private func reloadData() {
        assignments = LocalStorageManager.shared.assignments(isCompleted: isShowingCompleted)
        tableView.reloadData()
        updateEmptyState()
    }

    private func updateEmptyState() {
        if assignments.isEmpty {
            let title = isShowingCompleted ? "완료된 과제가 없습니다." : "등록된 과제가 없습니다."
            let description = isShowingCompleted
                ? "완료한 과제는 이곳에서 확인할 수 있습니다."
                : "+ 과제 추가 버튼을 눌러 과제를 등록해보세요."

            tableView.backgroundView = makeEmptyStateView(
                iconName: isShowingCompleted ? "checkmark.circle" : "square.and.pencil",
                title: title,
                description: description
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

    @objc private func filterChanged() {
        isShowingCompleted = filterControl.selectedSegmentIndex == 1
        reloadData()
    }

    @objc private func addAssignment() {
        let addAssignmentVC = AddAssignmentViewController()
        navigationController?.pushViewController(addAssignmentVC, animated: true)
    }
}

extension AssignmentViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return assignments.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: AssignmentCell.identifier,
            for: indexPath
        ) as? AssignmentCell else {
            return UITableViewCell()
        }

        let assignment = assignments[indexPath.row]

        cell.configure(with: assignment)
        cell.onCheckTapped = { [weak self] in
            LocalStorageManager.shared.toggleAssignmentCompleted(id: assignment.id)
            self?.reloadData()
        }

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        titleForHeaderInSection section: Int
    ) -> String? {
        if assignments.isEmpty {
            return nil
        }

        return isShowingCompleted ? "완료 과제" : "미완료 과제"
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)

        let selectedAssignment = assignments[indexPath.row]
        let editAssignmentVC = AddAssignmentViewController(assignment: selectedAssignment)
        navigationController?.pushViewController(editAssignmentVC, animated: true)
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
            let item = assignments[indexPath.row]
            LocalStorageManager.shared.deleteAssignment(id: item.id)
            reloadData()
        }
    }
}
