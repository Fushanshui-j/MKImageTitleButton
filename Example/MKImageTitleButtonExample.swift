//  Created by Fushanshui

import UIKit
import MKImageTitleButton

@main
final class MKAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = MKSceneDelegate.self
        return configuration
    }
}

final class MKSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        let navigation = UINavigationController(rootViewController: MKDemoController())
        navigation.view.tintColor = .systemIndigo
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        self.window = window
    }
}


/// 垂直排列演示内容，窄屏和横屏下可滚动。
@MainActor
class MKGallery: UIViewController {
    let stack = UIStackView()
    let status = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        let guide = scroll.contentLayoutGuide
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -24),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -40)
        ])
        status.textColor = .secondaryLabel
        status.font = .preferredFont(forTextStyle: .subheadline)
        status.numberOfLines = 0
    }

    func section(_ text: String) {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .headline)
        stack.addArrangedSubview(label)
    }

    func row(_ views: [UIView], equal: Bool = true) {
        let line = UIStackView(arrangedSubviews: views)
        line.spacing = 12
        line.alignment = .center
        line.distribution = equal ? .fillEqually : .fill
        stack.addArrangedSubview(line)
    }

    func action(_ title: String, _ block: @escaping () -> Void) -> UIButton {
        var config = UIButton.Configuration.tinted()
        config.title = title
        config.cornerStyle = .medium
        config.buttonSize = .large
        return UIButton(configuration: config, primaryAction: UIAction { _ in block() })
    }
}

final class MKDemoController: MKGallery {
    private let preview = MKImageTitleButton.make(
        title: "收藏作品", titleColor: .white, titleFont: .boldSystemFont(ofSize: 18),
        image: UIImage(systemName: "heart"), imagePadding: 10,
        contentInsets: .init(top: 14, leading: 22, bottom: 14, trailing: 22)
    )

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MKImageTitleButton"
        section("图文方向")
        row([tile("图标在前", "sun.max.fill", .leading, .systemOrange),
             tile("图标在后", "moon.stars.fill", .trailing, .systemIndigo)])
        row([tile("图标在上", "paperplane.fill", .top, .systemBlue),
             tile("图标在下", "leaf.fill", .bottom, .systemTeal)])

        section("单独使用")
        let text = MKImageTitleButton.make(title: "纯文字", titleColor: .systemIndigo)
        let icon = MKImageTitleButton.make(image: UIImage(systemName: "camera.fill"))
        icon.accessibilityLabel = "相机"
        for button in [text, icon] {
            style(button, height: 54)
            button.addAction(UIAction { [weak self, weak button] _ in
                self?.status.text = button?.currentTitle ?? "已点击相机"
            }, for: .touchUpInside)
        }
        row([text, icon])

        section("交互与间距")
        let backdrop = UIView()
        backdrop.backgroundColor = .systemIndigo
        backdrop.layer.cornerRadius = 18
        preview.mk_backgroundView = backdrop
        preview.tintColor = .white
        preview.mk_isHighlightEnabled = true
        preview.setImage(UIImage(systemName: "heart.fill"), for: .selected)
        preview.setTitle("取消收藏", for: .selected)
        preview.addAction(UIAction { [weak self] _ in self?.preview.isSelected.toggle() }, for: .touchUpInside)
        preview.heightAnchor.constraint(equalToConstant: 94).isActive = true
        stack.addArrangedSubview(preview)
        let gap = UISlider()
        gap.maximumValue = 40
        gap.value = 10
        gap.accessibilityLabel = "图文间距"
        gap.addAction(UIAction { [weak self, weak gap] _ in
            let value = CGFloat(gap?.value ?? 0)
            self?.preview.mk_imagePadding = value
            self?.status.text = "图文间距  \(Int(value)) pt"
        }, for: .valueChanged)
        stack.addArrangedSubview(gap)
        status.text = "点击上方卡片改变方向，拖动滑块调整间距。"
        stack.addArrangedSubview(status)
    }

    private func tile(_ title: String, _ symbol: String, _ edge: NSDirectionalRectEdge,
                      _ color: UIColor) -> UIButton {
        let button = MKImageTitleButton.make(title: title, titleColor: .label,
            titleFont: .systemFont(ofSize: 15, weight: .medium),
            image: UIImage(systemName: symbol), imagePlacement: edge, imagePadding: 9)
        button.mk_imageSize = CGSize(width: 25, height: 25)
        button.tintColor = color
        style(button, height: 96)
        button.addAction(UIAction { [weak self] _ in
            self?.preview.mk_imagePlacement = edge
            self?.status.text = "当前方向  ·  " + title
        }, for: .touchUpInside)
        return button
    }

    private func style(_ button: MKImageTitleButton, height: CGFloat) {
        button.mk_isHighlightEnabled = true
        button.backgroundColor = .secondarySystemGroupedBackground
        button.layer.cornerRadius = 18
        button.heightAnchor.constraint(equalToConstant: height).isActive = true
    }
}
