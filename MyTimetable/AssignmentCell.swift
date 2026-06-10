import UIKit

final class AssignmentCell: UITableViewCell {

    static let identifier = "AssignmentCell"

    var onCheckTapped: (() -> Void)?

    private let containerView = UIView()
    private let checkButton = UIButton(type: .system)

    private let titleLabel = UILabel()
    private let subjectLabel = UILabel()
    private let dueDateLabel = UILabel()
    private let memoLabel = UILabel()
    private let statusBadgeLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onCheckTapped = nil
        titleLabel.attributedText = nil
    }

    private func setupCell() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        setupContainer()
        setupCheckButton()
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

    private func setupCheckButton() {
        checkButton.tintColor = AppTheme.primary
        checkButton.addTarget(self, action: #selector(checkTapped), for: .touchUpInside)
        checkButton.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupLabels() {
        titleLabel.font = .boldSystemFont(ofSize: 19)
        titleLabel.textColor = AppTheme.text
        titleLabel.numberOfLines = 2

        subjectLabel.font = .systemFont(ofSize: 15)
        subjectLabel.textColor = AppTheme.primary

        dueDateLabel.font = .systemFont(ofSize: 15)
        dueDateLabel.textColor = AppTheme.subText

        memoLabel.font = .systemFont(ofSize: 14)
        memoLabel.textColor = AppTheme.subText
        memoLabel.numberOfLines = 2

        statusBadgeLabel.font = .boldSystemFont(ofSize: 12)
        statusBadgeLabel.textAlignment = .center
        statusBadgeLabel.layer.cornerRadius = 10
        statusBadgeLabel.clipsToBounds = true
        statusBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupLayout() {
        let titleRow = UIStackView(arrangedSubviews: [
            titleLabel,
            statusBadgeLabel
        ])
        titleRow.axis = .horizontal
        titleRow.spacing = 8
        titleRow.alignment = .center

        let textStack = UIStackView(arrangedSubviews: [
            titleRow,
            subjectLabel,
            dueDateLabel,
            memoLabel
        ])
        textStack.axis = .vertical
        textStack.spacing = 7
        textStack.translatesAutoresizingMaskIntoConstraints = false

        containerView.addSubview(checkButton)
        containerView.addSubview(textStack)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),

            checkButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 18),
            checkButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 18),
            checkButton.widthAnchor.constraint(equalToConstant: 34),
            checkButton.heightAnchor.constraint(equalToConstant: 34),

            textStack.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 18),
            textStack.leadingAnchor.constraint(equalTo: checkButton.trailingAnchor, constant: 12),
            textStack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -18),
            textStack.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -18),

            statusBadgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 58),
            statusBadgeLabel.heightAnchor.constraint(equalToConstant: 22)
        ])
    }

    func configure(with item: Assignment) {
        let imageName = item.isCompleted ? "checkmark.square.fill" : "square"
        checkButton.setImage(UIImage(systemName: imageName), for: .normal)

        if item.isCompleted {
            titleLabel.attributedText = NSAttributedString(
                string: item.title,
                attributes: [
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .foregroundColor: AppTheme.subText
                ]
            )

            statusBadgeLabel.text = "완료"
            statusBadgeLabel.textColor = .systemGreen
            statusBadgeLabel.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.14)
        } else {
            titleLabel.attributedText = nil
            titleLabel.text = item.title
            titleLabel.textColor = AppTheme.text

            statusBadgeLabel.text = "진행중"
            statusBadgeLabel.textColor = AppTheme.primary
            statusBadgeLabel.backgroundColor = AppTheme.primary.withAlphaComponent(0.14)
        }

        subjectLabel.text = "📘 \(item.subjectName)"
        dueDateLabel.text = "마감일: \(DateManager.dateText(item.dueDate))"

        if item.memo.isEmpty {
            memoLabel.text = "메모 없음"
        } else {
            memoLabel.text = item.memo
        }
    }

    @objc private func checkTapped() {
        onCheckTapped?()
    }
}
