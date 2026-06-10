import UIKit

final class SettingsViewController: UIViewController {

    private let stackView = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "설정"
        view.backgroundColor = AppTheme.background
        navigationController?.navigationBar.prefersLargeTitles = true

        setupLayout()
    }

    private func setupLayout() {
        stackView.axis = .vertical
        stackView.spacing = 18
        stackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 30),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])

        stackView.addArrangedSubview(makeInfoCard(
            title: "MyTimetable",
            description: "대학생을 위한 시간표 및 과제 관리 앱입니다."
        ))

        stackView.addArrangedSubview(makeInfoCard(
            title: "저장 방식",
            description: "수업과 과제 데이터는 UserDefaults를 이용해 기기 내부에 저장됩니다."
        ))

        stackView.addArrangedSubview(makeInfoCard(
            title: "개발 환경",
            description: "Xcode, Swift, UIKit 기반으로 구현되었습니다."
        ))
    }

    private func makeInfoCard(title: String, description: String) -> UIView {
        let card = UIView()
        AppTheme.roundedCard(card)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .boldSystemFont(ofSize: 20)
        titleLabel.textColor = AppTheme.text

        let descriptionLabel = UILabel()
        descriptionLabel.text = description
        descriptionLabel.font = .systemFont(ofSize: 16)
        descriptionLabel.textColor = AppTheme.subText
        descriptionLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [titleLabel, descriptionLabel])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])

        return card
    }
}
