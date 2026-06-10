import UIKit

final class AddClassViewController: UIViewController {

    private let editingClass: ClassSchedule?

    private let scrollView = UIScrollView()
    private let stackView = UIStackView()

    private let classNameField = UITextField()
    private let professorNameField = UITextField()
    private let classroomField = UITextField()

    private let weekdayControl = UISegmentedControl(items: Weekday.allCases.map { $0.fullTitle })

    private let startTimePicker = UIDatePicker()
    private let endTimePicker = UIDatePicker()

    private let saveButton = UIButton(type: .system)

    init(classSchedule: ClassSchedule? = nil) {
        self.editingClass = classSchedule
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.editingClass = nil
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = editingClass == nil ? "수업 등록" : "수업 수정"
        view.backgroundColor = AppTheme.background

        setupLayout()
        setupFields()
        setupPickers()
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
                title: "강의명",
                field: classNameField,
                placeholder: "예: iOS 프로그래밍"
            )
        )

        stackView.addArrangedSubview(
            makeFieldGroup(
                title: "교수명",
                field: professorNameField,
                placeholder: "예: 홍길동"
            )
        )

        stackView.addArrangedSubview(
            makeFieldGroup(
                title: "강의실",
                field: classroomField,
                placeholder: "예: 공학관 301호"
            )
        )

        weekdayControl.selectedSegmentIndex = 0
        stackView.addArrangedSubview(
            makeCustomGroup(title: "요일", contentView: weekdayControl)
        )
    }

    private func setupPickers() {
        startTimePicker.datePickerMode = .time
        startTimePicker.preferredDatePickerStyle = .wheels

        endTimePicker.datePickerMode = .time
        endTimePicker.preferredDatePickerStyle = .wheels

        let calendar = Calendar.current
        let now = Date()

        startTimePicker.date = calendar.date(
            bySettingHour: 9,
            minute: 0,
            second: 0,
            of: now
        ) ?? now

        endTimePicker.date = calendar.date(
            bySettingHour: 10,
            minute: 30,
            second: 0,
            of: now
        ) ?? now

        stackView.addArrangedSubview(
            makeCustomGroup(title: "시작 시간", contentView: startTimePicker)
        )

        stackView.addArrangedSubview(
            makeCustomGroup(title: "종료 시간", contentView: endTimePicker)
        )
    }

    private func setupButton() {
        saveButton.setTitle(editingClass == nil ? "등록하기" : "수정하기", for: .normal)
        AppTheme.primaryButton(saveButton)
        saveButton.addTarget(self, action: #selector(saveClass), for: .touchUpInside)

        stackView.addArrangedSubview(saveButton)
    }

    private func configureForEditIfNeeded() {
        guard let editingClass = editingClass else {
            return
        }

        classNameField.text = editingClass.className
        professorNameField.text = editingClass.professorName
        classroomField.text = editingClass.classroom
        weekdayControl.selectedSegmentIndex = editingClass.dayOfWeek.rawValue
        startTimePicker.date = editingClass.startTime
        endTimePicker.date = editingClass.endTime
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

    @objc private func saveClass() {
        let className = classNameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let professorName = professorNameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let classroom = classroomField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard !className.isEmpty else {
            showAlert(message: "강의명을 입력해주세요.")
            return
        }

        guard DateManager.isValidTimeRange(
            startTime: startTimePicker.date,
            endTime: endTimePicker.date
        ) else {
            showAlert(message: "종료 시간은 시작 시간보다 늦어야 합니다.")
            return
        }

        let weekday = Weekday(rawValue: weekdayControl.selectedSegmentIndex) ?? .monday

        let hasConflict = LocalStorageManager.shared.hasClassTimeConflict(
            dayOfWeek: weekday,
            startTime: startTimePicker.date,
            endTime: endTimePicker.date,
            excludingClassId: editingClass?.id
        )

        guard !hasConflict else {
            showAlert(message: "같은 요일에 시간이 겹치는 수업이 이미 등록되어 있습니다.")
            return
        }

        let classId = editingClass?.id ?? UUID()

        let classSchedule = ClassSchedule(
            id: classId,
            className: className,
            professorName: professorName.isEmpty ? "미입력" : professorName,
            classroom: classroom.isEmpty ? "미입력" : classroom,
            dayOfWeek: weekday,
            startTime: startTimePicker.date,
            endTime: endTimePicker.date
        )

        if editingClass == nil {
            LocalStorageManager.shared.addClass(classSchedule)
        } else {
            LocalStorageManager.shared.updateClass(classSchedule)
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

extension UITextField {
    func setLeftPadding(_ amount: CGFloat) {
        let paddingView = UIView(
            frame: CGRect(x: 0, y: 0, width: amount, height: 1)
        )
        leftView = paddingView
        leftViewMode = .always
    }
}
