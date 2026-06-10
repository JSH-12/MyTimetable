import UIKit

final class AddAssignmentViewController: UIViewController {

    private let editingAssignment: Assignment?

    private let scrollView = UIScrollView()
    private let stackView = UIStackView()

    private let titleField = UITextField()
    private let subjectField = UITextField()
    private let dueDatePicker = UIDatePicker()
    private let memoTextView = UITextView()

    private let saveButton = UIButton(type: .system)

    init(assignment: Assignment? = nil) {
        self.editingAssignment = assignment
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.editingAssignment = nil
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = editingAssignment == nil ? "과제 등록" : "과제 수정"
        view.backgroundColor = AppTheme.background

        setupLayout()
        setupFields()
        setupButton()
        configureForEditIfNeeded()
    }

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false

        stackView.axis = .vertical
        stackView.spacing = 18

        view.addSubview(scrollView)
        scrollView.addSubview(stackView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -30),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }

    private func setupFields() {
        stackView.addArrangedSubview(
            makeFieldGroup(
                title: "과제명",
                field: titleField,
                placeholder: "예: 미니프로젝트 계획서"
            )
        )

        stackView.addArrangedSubview(
            makeFieldGroup(
                title: "과목명",
                field: subjectField,
                placeholder: "예: iOS 프로그래밍"
            )
        )

        dueDatePicker.datePickerMode = .date
        dueDatePicker.preferredDatePickerStyle = .inline
        stackView.addArrangedSubview(
            makeCustomGroup(title: "마감일", contentView: dueDatePicker)
        )

        memoTextView.backgroundColor = AppTheme.card
        memoTextView.layer.cornerRadius = 12
        memoTextView.layer.borderWidth = 1
        memoTextView.layer.borderColor = AppTheme.border.cgColor
        memoTextView.font = .systemFont(ofSize: 16)
        memoTextView.heightAnchor.constraint(equalToConstant: 140).isActive = true

        stackView.addArrangedSubview(
            makeCustomGroup(title: "메모", contentView: memoTextView)
        )
    }

    private func setupButton() {
        saveButton.setTitle(editingAssignment == nil ? "등록하기" : "수정하기", for: .normal)
        AppTheme.primaryButton(saveButton)
        saveButton.addTarget(self, action: #selector(saveAssignment), for: .touchUpInside)

        stackView.addArrangedSubview(saveButton)
    }

    private func configureForEditIfNeeded() {
        guard let editingAssignment = editingAssignment else {
            return
        }

        titleField.text = editingAssignment.title
        subjectField.text = editingAssignment.subjectName
        dueDatePicker.date = editingAssignment.dueDate
        memoTextView.text = editingAssignment.memo
    }

    private func makeFieldGroup(
        title: String,
        field: UITextField,
        placeholder: String
    ) -> UIView {
        field.placeholder = placeholder
        field.backgroundColor = AppTheme.card
        field.layer.cornerRadius = 12
        field.layer.borderWidth = 1
        field.layer.borderColor = AppTheme.border.cgColor
        field.font = .systemFont(ofSize: 16)
        field.setLeftPadding(14)
        field.heightAnchor.constraint(equalToConstant: 48).isActive = true

        return makeCustomGroup(title: title, contentView: field)
    }

    private func makeCustomGroup(title: String, contentView: UIView) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .boldSystemFont(ofSize: 16)
        titleLabel.textColor = AppTheme.text

        let stack = UIStackView(arrangedSubviews: [titleLabel, contentView])
        stack.axis = .vertical
        stack.spacing = 8

        return stack
    }

    @objc private func saveAssignment() {
        let title = titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let subject = subjectField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let memo = memoTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !title.isEmpty else {
            showAlert(message: "과제명을 입력해주세요.")
            return
        }

        let assignmentId = editingAssignment?.id ?? UUID()
        let isCompleted = editingAssignment?.isCompleted ?? false

        let assignment = Assignment(
            id: assignmentId,
            title: title,
            subjectName: subject.isEmpty ? "미입력" : subject,
            dueDate: dueDatePicker.date,
            memo: memo,
            isCompleted: isCompleted
        )

        if editingAssignment == nil {
            LocalStorageManager.shared.addAssignment(assignment)
        } else {
            LocalStorageManager.shared.updateAssignment(assignment)
        }

        navigationController?.popViewController(animated: true)
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(
            title: "입력 오류",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
}
