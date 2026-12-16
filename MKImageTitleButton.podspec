Pod::Spec.new do |s|
  s.name = 'MKImageTitleButton'
  s.version = '1.0.0'
  s.summary = '支持图文排列、间距和自定义背景的 UIKit 按钮。'
  s.homepage = 'https://github.com/Fushanshui-j/MKImageTitleButton'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKImageTitleButton.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKImageTitleButton/**/*.swift'
end
