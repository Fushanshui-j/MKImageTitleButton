//  MKImageTitleButton.swift
//  Created by Fushanshui

import UIKit

/// 支持纯文本、纯图片和图文组合的 `.custom` 按钮。
///
/// - Important: 按钮通过 `layoutSubviews()` 布局原生 `imageView` 和 `titleLabel`。
///   请保持 `configuration` 为 `nil`，避免使用 `configurationUpdateHandler`
///   及依赖 `UIButton.Configuration` 的扩展方法。
///
/// 使用 `init(imagePlacement:imagePadding:contentInsets:)` 或 `make(...)` 创建。
/// 通过 `setTitle(_:for:)`、`setTitleColor(_:for:)`、`setImage(_:for:)` 和
/// `setBackgroundImage(_:for:)` 等设置各状态的内容。按下时默认不进入高亮状态。
///
/// 标题默认单行居中，超长时在末尾显示省略号。普通标题的字体由 `titleLabel?.font` 指定。
/// 请将 `numberOfLines` 设为 2 或更多行（0 表示不限行数），并留足按钮高度。
///
/// 按钮的自然尺寸由图文、间距和内边距决定。空间受限时优先为图片分配空间，
/// 标题使用剩余区域。背景图片和 `mk_backgroundView` 均不参与尺寸计算。
public final class MKImageTitleButton: UIButton {

    /// 图片相对于标题的位置。`.leading` 和 `.trailing` 跟随界面布局方向。
    /// 未指定方向或同时指定多个方向时，按 `.leading` 布局。
    public var mk_imagePlacement: NSDirectionalRectEdge {
        didSet { mk_invalidateLayout() }
    }

    /// 图片视图的目标尺寸。默认 `.zero` 使用当前图片的自然尺寸，并计入当前状态的符号配置。
    /// 空间不足时按目标尺寸等比缩小。当前状态没有图片时不占位。
    public var mk_imageSize: CGSize = .zero {
        didSet { mk_invalidateLayout() }
    }

    /// 图片与标题之间的间距，默认 5 pt。仅在两者同时显示时生效，负值按 0 处理。
    public var mk_imagePadding: CGFloat {
        didSet { mk_invalidateLayout() }
    }

    /// 图文区域的内边距，默认 `nil` 表示无留白。各边负值按 0 处理，不影响背景布局。
    public var mk_contentInsets: NSDirectionalEdgeInsets? {
        didSet { mk_invalidateLayout() }
    }

    /// 自定义背景视图，例如用于模糊背景的 `UIVisualEffectView`。
    ///
    /// 按钮会关闭该视图的交互，并在布局时将其铺满 `bounds`，置于背景图片之上、
    /// 前景图片和标题之下。替换或设为 `nil` 时移除旧视图，保留原生背景图片。
    public var mk_backgroundView: UIView? {
        didSet {
            guard oldValue !== mk_backgroundView else { return }
            oldValue?.removeFromSuperview()
            if let background = mk_backgroundView {
                background.isUserInteractionEnabled = false
            }
            setNeedsLayout()
        }
    }

    /// 是否允许按钮进入高亮状态，默认 `false`。
    /// 关闭时立即取消高亮，按下按钮也不会显示为 `.highlighted` 设置的内容。
    public var mk_isHighlightEnabled: Bool = false {
        didSet {
            if !mk_isHighlightEnabled {
                super.isHighlighted = false
            }
        }
    }

    public override var isHighlighted: Bool {
        get {
            super.isHighlighted
        }
        set {
            super.isHighlighted = mk_isHighlightEnabled && newValue
        }
    }

    // 单独切换对齐方式时也要触发自定义布局。
    public override var contentHorizontalAlignment: UIControl.ContentHorizontalAlignment {
        didSet { setNeedsLayout() }
    }

    public override var contentVerticalAlignment: UIControl.ContentVerticalAlignment {
        didSet { setNeedsLayout() }
    }

    /// 首次布局前 `titleLabel` 可能尚未更新，用独立标签测量当前状态的标题。
    private lazy var mk_measuringLabel = UILabel()
    private var mk_measuredWidth: CGFloat = 0

    /// 创建空按钮，指定图片相对标题的位置、图文间距和内容内边距。
    public init(imagePlacement: NSDirectionalRectEdge, imagePadding: CGFloat = 5, contentInsets: NSDirectionalEdgeInsets? = nil) {
        mk_imagePlacement = imagePlacement
        mk_imagePadding = imagePadding
        mk_contentInsets = contentInsets
        super.init(frame: .zero)
        configureButton()
    }

    public required init?(coder: NSCoder) {
        mk_imagePlacement = .leading
        mk_imagePadding = 5
        mk_contentInsets = nil
        super.init(coder: coder)
        configureButton()
    }

    private func configureButton() {
        titleLabel?.numberOfLines = 1
        titleLabel?.lineBreakMode = .byTruncatingTail
        titleLabel?.textAlignment = .center
        titleLabel?.clipsToBounds = true
        imageView?.contentMode = .scaleAspectFit
        imageView?.clipsToBounds = true
    }

    /// 创建按钮并设置 `.normal` 状态的内容。图片默认位于标题的 `.leading` 侧。
    /// `titleFont` 直接设置到 `titleLabel`，由各状态的普通标题共用。
    public static func make(
        title: String? = nil,
        titleColor: UIColor? = nil,
        titleFont: UIFont? = nil,
        image: UIImage? = nil,
        imagePlacement: NSDirectionalRectEdge = .leading,
        imagePadding: CGFloat = 5,
        backgroundImage: UIImage? = nil,
        contentInsets: NSDirectionalEdgeInsets? = nil
    ) -> MKImageTitleButton {
        let button = MKImageTitleButton(imagePlacement: imagePlacement, imagePadding: imagePadding, contentInsets: contentInsets)
        if let title { button.setTitle(title, for: .normal) }
        if let titleColor { button.setTitleColor(titleColor, for: .normal) }
        if let titleFont { button.titleLabel?.font = titleFont }
        if let image { button.setImage(image, for: .normal) }
        if let backgroundImage { button.setBackgroundImage(backgroundImage, for: .normal) }
        return button
    }

    private var mk_naturalSize: CGSize {
        mk_measure(in: .init(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)).size
    }

    public override var intrinsicContentSize: CGSize {
        var size = mk_naturalSize
        // 保留自然宽度，避免约束放宽后按钮仍停留在上一次换行的宽度。
        if titleLabel?.numberOfLines != 1, bounds.width > 0, bounds.width < size.width {
            size.height = mk_measure(in: .init(width: bounds.width, height: CGFloat.greatestFiniteMagnitude)).size.height
        }
        return size
    }

    public override func sizeToFit() {
        frame.size = mk_naturalSize
    }

    /// 宽、高分别作为测量上限。传入 `.zero` 返回自然尺寸，单边非正值表示该方向不限。
    /// 实际布局仍受按钮的 `bounds` 限制。
    public override func sizeThatFits(_ size: CGSize) -> CGSize {
        let limit = CGSize(
            width: size.width > 0 ? size.width : .greatestFiniteMagnitude,
            height: size.height > 0 ? size.height : .greatestFiniteMagnitude
        )
        return mk_measure(in: limit).size
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        // 访问原生 imageView 可能触发 UIKit 重新布局，先取出子视图，再读取最终 bounds。
        let imageView = self.imageView
        let titleLabel = self.titleLabel

        if let background = mk_backgroundView {
            background.frame = bounds
            // subviews 从后向前排列。将背景紧贴图文中较低的一层插入，无需访问 UIKit 私有背景视图。
            let views = subviews
            if let index = views.firstIndex(where: { $0 === imageView || $0 === titleLabel }),
               index == 0 || views[index - 1] !== background {
                insertSubview(background, belowSubview: views[index])
            } else if background.superview !== self {
                insertSubview(background, at: 0)
            }
        }

        let layout = mk_measure(in: bounds.size)
        let insets = mk_insets
        let extraX = max(0, bounds.width - layout.size.width)
        let extraY = max(0, bounds.height - layout.size.height)
        let rtl = effectiveUserInterfaceLayoutDirection == .rightToLeft
        var origin = CGPoint(x: bounds.minX + insets.left, y: bounds.minY + insets.top)
        var title = layout.title

        switch contentHorizontalAlignment {
        case .left: break
        case .right: origin.x += extraX
        case .leading: origin.x += rtl ? extraX : 0
        case .trailing: origin.x += rtl ? 0 : extraX
        case .fill where title.width > 0:
            title.width = (mk_isVertical ? max(title.width, layout.image.width) : title.width) + extraX
        default: origin.x += extraX / 2
        }
        switch contentVerticalAlignment {
        case .top: break
        case .bottom: origin.y += extraY
        case .fill where title.height > 0:
            title.height = (mk_isVertical ? title.height : max(title.height, layout.image.height)) + extraY
        default: origin.y += extraY / 2
        }

        let image = layout.image
        var imageOrigin = origin
        var titleOrigin = origin
        if mk_isVertical {
            imageOrigin.x += max(0, title.width - image.width) / 2
            titleOrigin.x += max(0, image.width - title.width) / 2
            if mk_imagePlacement == .top {
                titleOrigin.y += image.height + layout.gap
            } else {
                imageOrigin.y += title.height + layout.gap
            }
        } else {
            imageOrigin.y += max(0, title.height - image.height) / 2
            titleOrigin.y += max(0, image.height - title.height) / 2
            if (mk_imagePlacement == .trailing) != rtl {
                imageOrigin.x += title.width + layout.gap
            } else {
                titleOrigin.x += image.width + layout.gap
            }
        }

        imageView?.frame = CGRect(origin: imageOrigin, size: image)
        titleLabel?.frame = CGRect(origin: titleOrigin, size: title)

        // 最后再通知 Auto Layout 重新计算多行高度，避免旧布局覆盖新一轮的标题位置。
        if mk_measuredWidth != bounds.width {
            mk_measuredWidth = bounds.width
            if titleLabel?.numberOfLines != 1 { invalidateIntrinsicContentSize() }
        }
    }
}

private extension MKImageTitleButton {
    func mk_invalidateLayout() {
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    var mk_isVertical: Bool {
        mk_imagePlacement == .top || mk_imagePlacement == .bottom
    }

    /// 将方向边距转换为当前界面方向的物理边距。
    var mk_insets: UIEdgeInsets {
        let value = mk_contentInsets ?? .zero
        let rtl = effectiveUserInterfaceLayoutDirection == .rightToLeft
        return UIEdgeInsets(
            top: max(0, value.top),
            left: max(0, rtl ? value.trailing : value.leading),
            bottom: max(0, value.bottom),
            right: max(0, rtl ? value.leading : value.trailing)
        )
    }

    /// 测量和实际布局共用同一套规则。先保留图片，再将剩余空间交给标题。
    func mk_measure(in limit: CGSize) -> (size: CGSize, image: CGSize, title: CGSize, gap: CGFloat) {
        let insets = mk_insets
        let width = max(0, limit.width - insets.left - insets.right)
        let height = max(0, limit.height - insets.top - insets.bottom)
        let image = mk_fittedImageSize(width: width, height: height)

        var gap = image == .zero ? 0 : max(0, mk_imagePadding)
        let title = mk_titleSize(
            width: mk_isVertical ? width : width - image.width - gap,
            height: mk_isVertical ? height - image.height - gap : height
        )
        if title == .zero { gap = 0 }

        let contentWidth = mk_isVertical ? max(image.width, title.width) : image.width + gap + title.width
        let contentHeight = mk_isVertical ? image.height + gap + title.height : max(image.height, title.height)
        let size = CGSize(
            width: min(limit.width, contentWidth + insets.left + insets.right),
            height: min(limit.height, contentHeight + insets.top + insets.bottom)
        )
        return (size, image, title, gap)
    }

    /// 当前状态没有图片时，不为指定尺寸和图文间距预留空间。
    func mk_fittedImageSize(width: CGFloat, height: CGFloat) -> CGSize {
        guard let currentImage else { return .zero }
        let size: CGSize
        if mk_imageSize != .zero {
            size = mk_imageSize
        } else if currentImage.isSymbolImage, let configuration = currentPreferredSymbolConfiguration {
            // currentImage.size 不包含按钮为当前状态指定的符号配置。
            size = currentImage.applyingSymbolConfiguration(configuration)?.size ?? currentImage.size
        } else {
            size = currentImage.size
        }
        guard size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0 else { return .zero }
        let scale = min(1, width / size.width, height / size.height)
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    /// 使用 UILabel 的排版规则处理行数、断行和富文本。
    func mk_titleSize(width: CGFloat, height: CGFloat) -> CGSize {
        guard width > 0, height > 0, let titleLabel else { return .zero }
        let text = currentAttributedTitle?.string ?? currentTitle
        guard let text, !text.isEmpty else { return .zero }
        let label = mk_measuringLabel
        label.font = titleLabel.font
        label.numberOfLines = titleLabel.numberOfLines
        label.lineBreakMode = titleLabel.lineBreakMode
        if let attributedTitle = currentAttributedTitle {
            label.attributedText = attributedTitle
        } else {
            label.text = text
        }
        let size = label.sizeThatFits(CGSize(width: width, height: CGFloat.greatestFiniteMagnitude))
        return CGSize(width: min(width, size.width), height: min(height, size.height))
    }
}
