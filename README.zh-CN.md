# Dandelion

<p align="center">
  <img src="assets/dandelion-icon.png" width="128" alt="Dandelion">
</p>

<p align="center">
  <a href="README.md">English</a> | <strong>简体中文</strong>
</p>

一款原生 SwiftUI 密码生成器，支持 iOS 和 macOS。

## 功能

- **选项页**：选择字符集（大写字母、小写字母、数字、特殊字符），通过步进器（+/-）调整密码长度和数量。
- **预设**：标准 / 可读 / 强密码。
- **密码列表**：点击刷新按钮按当前选项生成密码；点击任意一行密码即可复制到剪贴板。
- **剪贴板安全**：可选的复制后自动清除（延迟时间可配置）。
- **可读性控制**：排除易混淆字符（O/0/I/l），并可选择符号集。

## 项目结构

```
Dandelion/
  App/DandelionApp.swift             SwiftUI App 入口
  Models/PasswordOptions.swift       密码策略状态
  Models/PasswordGeneratorService.swift  密码生成逻辑
  Models/PasswordStore.swift         视图间共享的 ObservableObject
  Models/Localization.swift          中英文本地化支持
  Views/ContentView.swift            主视图容器
  Views/OptionsView.swift            选项页面
  Views/PasswordListView.swift       密码列表 + 复制/刷新
  Assets.xcassets/                   App 图标 / 主题色
DandelionTests/
  DandelionServiceTests.swift        单元测试
assets/
  dandelion-icon.png                 项目图标（源图）
scripts/
  make-icon.swift                    重新生成 assets/dandelion-icon.png
project.yml                          XcodeGen 项目配置
Dandelion.xcodeproj                  自动生成的 Xcode 项目
```

项目图标：`assets/dandelion-icon.png`，可通过 `swift scripts/make-icon.swift` 重新生成。

## 构建

Xcode 项目通过 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 从 `project.yml` 生成：

```bash
brew install xcodegen   # 一次性安装
xcodegen generate
open Dandelion.xcodeproj
```

会生成两个 target：`Dandelion-iOS` 和 `Dandelion-macOS`，共用同一份源码目录。应用的显示名称是 `Dandelion`。

## 测试

在 Xcode 中运行 macOS 单元测试（Test），或使用 `xcodebuild`。

## 已知环境问题

在这台机器上，`xcodebuild` 可能无法加载 `IDESimulatorFoundation` 插件。如果遇到这个问题，可以使用 Xcode.app 的图形界面，或者直接对 Swift 源码做类型检查：

```bash
swiftc -typecheck -sdk $(xcrun --sdk macosx --show-sdk-path) -target arm64-apple-macosx14.0 Dandelion/App/*.swift Dandelion/Models/*.swift Dandelion/Views/*.swift
```
