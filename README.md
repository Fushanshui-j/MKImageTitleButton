# MKImageTitleButton

支持图文排列、间距和自定义背景的 UIKit 按钮。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

克隆仓库后，在 Xcode 打开 [MKImageTitleButtonExample.xcodeproj](Example/MKImageTitleButtonExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。示例工程已配置好组件依赖，可在 [示例源码](Example/MKImageTitleButtonExample.swift) 中查看完整实现。

UIKit 演示四种图文方向、纯文字和纯图片。点击方向卡片，拖动滑块调整间距，再点收藏按钮切换选中状态。

<img src="Docs/MKImageTitleButton1.jpg" width="275" alt="MKImageTitleButton 示例">
<img src="Docs/MKImageTitleButton2.jpg" width="275" alt="MKImageTitleButton 另一种显示状态">

## 案例演练 · 做一个可切换状态的收藏按钮

1. 点「图标在上」，观察下方预览按钮的图标移到标题上方。再点「图标在后」，观察它变为横向排列。方向由 `mk_imagePlacement` 控制。
2. 拖动「图文间距」滑块，从 0 调到 40 pt。预览中的图标和文字逐渐分开，状态文字同步显示间距。按钮内容离边框的距离由 `contentInsets` 单独设置。
3. 点击「收藏作品」，标题切换成「取消收藏」。再点一次回到初始状态。方向和间距保持不变。
4. 点击「纯文字」和相机图标，观察下方点击提示。只有图片的按钮应设置 `accessibilityLabel`，示例使用「相机」。

**接入提示**　给选中状态设置标题和图片后，还要在点击回调中切换 `isSelected`。若按钮宽度固定且长标题被压缩，先检查图片尺寸、间距和内边距占用了多少可用宽度。

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKImageTitleButton.git`，选择分支 `master`，将 `MKImageTitleButton` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKImageTitleButton.git", branch: "master")

// target.dependencies
.product(name: "MKImageTitleButton", package: "MKImageTitleButton")
```

### CocoaPods

```ruby
pod 'MKImageTitleButton', :git => 'https://github.com/Fushanshui-j/MKImageTitleButton.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## UIKit 用法

将下方控件创建代码放在控制器的 `viewDidLoad()` 中，导入语句放在文件顶部。

```swift
import UIKit
import MKImageTitleButton

let button = MKImageTitleButton.make(
    title: "收藏作品", titleColor: .label,
    image: UIImage(systemName: "heart"),
    imagePlacement: .top, imagePadding: 8,
    contentInsets: .init(top: 12, leading: 16, bottom: 12, trailing: 16)
)
button.mk_imageSize = CGSize(width: 24, height: 24)
button.mk_isHighlightEnabled = true
button.setTitle("取消收藏", for: .selected)
button.setImage(UIImage(systemName: "heart.fill"), for: .selected)
button.addAction(UIAction { [weak button] _ in
    button?.isSelected.toggle()
}, for: .touchUpInside)

view.addSubview(button)
button.translatesAutoresizingMaskIntoConstraints = false
NSLayoutConstraint.activate([
    button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
    button.centerYAnchor.constraint(equalTo: view.centerYAnchor)
])
```

- `mk_imagePlacement` 支持 `.leading`、`.trailing`、`.top`、`.bottom`。前后方向遵循布局方向。
- 只传入标题或图片即可显示单项。用 `mk_imagePadding` 改变图文间距，用 `mk_contentInsets` 设置内容边距。
- `mk_backgroundView` 可放自定义背景，静态背景图可用工厂方法的 `backgroundImage` 参数。
- 文字字体用 `titleLabel?.font` 设置。也可在 XIB 或 Storyboard 中将 UIButton 的 Class 和 Module 设为 `MKImageTitleButton`，Type 选 Custom，Style 选 Default，保持 `configuration == nil`。解码后默认图片在前、间距 5 pt。可在 `viewDidLoad` 中通过 IBOutlet 调整 `mk_imagePlacement` 和 `mk_imagePadding`。

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
