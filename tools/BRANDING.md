# 萤石 7.99 原型构建说明

- 显示名称：萤石（`CFBundleDisplayName`）；版本 7.99（`CFBundleShortVersionString`），构建号 799。
- 图标来源：原版 App 包内的透明底彩色风车图标 `icon@3x.png`（180×180 RGBA），把透明像素铺到纯白底后作为 AppIcon 母版。
- 母版文件：`tools/app_icon_180.png`（180×180 RGB，无透明通道），sha256 `ef4796dcc3f23890cdac85e78bdcaf1331d6f0c83cf60c05e4c748b8d89735dc`；CI 构建前从 CDN 拉取并校验哈希。
- `tools/apply_branding.py` 在 `generate_xcode_project.py` 之后运行：写入 Info.plist 名称/版本，生成 `Assets.xcassets/AppIcon.appiconset`（iPhone + iPad 全部尺寸），并在 `project.pbxproj` 补上资源引用、Resources 构建阶段和 `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon`。
- 构建产物：未签名 IPA「Yingshi_7.99_unsigned.ipa」，发布在 Release `ui-prototype-latest`。
