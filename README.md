# MKImageTitleButton

支持图文排列、间距和自定义背景的 UIKit 按钮。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

用 Xcode 打开 [示例工程](Example/MKImageTitleButtonExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。工程通过相对路径引用本地包。[查看完整示例](Example/MKImageTitleButtonExample.swift)。

点击星标切换收藏状态。改变 imagePlacement 可以把图标放在文字上方、下方、前侧或尾侧。mk_imageSize 控制图片尺寸，mk_contentInsets 控制内边距。仅支持代码初始化。

## Swift Package Manager

本地开发时在 Xcode 中选择 File → Add Package Dependencies → Add Local，选择本仓库根目录并勾选 `MKImageTitleButton`。使用远程版本时，添加以下依赖，并在目标的 dependencies 中添加 `.product(name: "MKImageTitleButton", package: "MKImageTitleButton")`。

```swift
.package(url: "https://github.com/Fushanshui-j/MKImageTitleButton.git", from: "1.0.0")
```

## CocoaPods

在 Podfile 的应用 target 内添加以下一行，按实际目录调整路径，再运行 `pod install` 并打开生成的 workspace。

```ruby
pod 'MKImageTitleButton', :path => '../MKImageTitleButton'
# 使用远程版本时，可将上面一行替换成下面一行
# pod 'MKImageTitleButton', :git => 'https://github.com/Fushanshui-j/MKImageTitleButton.git', :tag => '1.0.0'
```

依赖情况：仅使用系统框架。

## 使用片段

```swift
import MKImageTitleButton

let button = MKImageTitleButton.make(
    title: "收藏", titleColor: .systemBlue,
    image: UIImage(systemName: "star"),
    imagePlacement: .top, imagePadding: 8
)
button.addAction(UIAction { [weak button] _ in
    guard let button else { return }
    button.isSelected.toggle()
    button.setImage(UIImage(systemName: button.isSelected ? "star.fill" : "star"), for: .normal)
}, for: .touchUpInside)
```

## 作者

[Fushanshui](https://github.com/Fushanshui-j)

## 许可

见 [LICENSE](LICENSE)。
