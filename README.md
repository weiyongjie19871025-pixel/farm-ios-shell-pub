# 农场助手 iOS 壳（公开构建库）

把 QQ 农场面板包成 iPhone App：全屏 WKWebView 加载面板地址，App 内可改地址（三指长按 1.5 秒回设置页）。

由 GitHub Actions 在 macOS runner 上编译**未签名 ipa**，产物同时上传到 Release，免登录下载。

## 用法

1. 仓库 → Actions → 选 build-ipa → Run workflow（推 main 也会自动跑）
2. 构建完 → Releases 里的 build-<run> 附件 `FarmAssistant.ipa`
3. Windows 上用 Sideloadly 配免费 Apple ID 签名装到 iPhone

## 改配置

| 想改什么 | 改哪里 |
|---|---|
| 桌面显示名 | `Resources/Info.plist` → `CFBundleDisplayName` |
| Bundle ID | `project.yml` → `PRODUCT_BUNDLE_IDENTIFIER` |
| 默认服务器地址 | `Sources/SettingsView.swift` → `defaultURL` |
| 图标 | `Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png`（1024×1024，无透明） |

免费签名的 App 7 天过期，到期重新用 Sideloadly 签一次，数据保留。
