# 门口 App 主页 UI 重构原型

## 当前状态

这是一套**可交互高保真预览 + SwiftUI 组件骨架**，用于先锁定主页信息架构、组件位置和滚动联动。

- HTML 预览已生成展开态、收缩态截图，并按 iOS 26/27 液态玻璃方向重绘控件材质。
- SwiftUI 源码已按组件拆分；iOS 26+ 使用系统 `glassEffect`，深色时间胶囊使用 `Glass.tint`，旧系统回退到 `ultraThinMaterial`。
- 已生成可直接用 Xcode 打开的 `MenkouUIPrototype.xcodeproj`，并提供 `tools/generate_xcode_project.py` 与 GitHub Actions macOS 构建工作流。
- GitHub Actions macOS 运行器已成功编译 iOS Simulator 版本：run #7，commit `326adbcbc320863727dc0a5df5dce022e5aa5f5d`，耗时 1m 7s。
- 原型中的视频、事件、消息均为样例数据；尚未接入 VideoGo 原有视频播放器、事件列表、访客密码和设备管理路由。

## 已锁定的界面口径

1. 底部为液态玻璃悬浮三栏：`主页`、`消息`、`设置`。
2. 上滑时搜索栏与底栏联动收缩；收缩后底栏变为左下角圆形主页按钮。点击圆形按钮会回到主页并展开三栏，下滑也可展开。
3. 搜索栏右侧只保留全局“更多”，不保留语音搜索按钮和语音功能。
4. 删除紫色推广云、广告和营销入口。
5. 门锁监控窗口是主页核心区域。
6. 监控卡下方保留：
   - `实时视频`
   - `访客密码`
   - 横向事件缩略图
   - 缩略图时间标签
   - 事件区右侧 `更多`
7. 两个“更多”职责不同：
   - 搜索栏右侧：全局设备管理、添加设备、分组等。
   - 事件区右侧：当前门锁的全部事件、录像和筛选。

## 液态玻璃视觉规范

三张参考图只用于提取材质语言，不复制视频流、音乐推荐或聊天列表的信息架构。

| 元素 | 玻璃处理 |
|---|---|
| 搜索栏、全局更多、实时视频/访客密码按钮 | `regular.interactive()` 玻璃；浅色内描边、顶部高光、柔和投影；按压缩放至 0.965 |
| 底部三栏 | 连续圆角悬浮玻璃容器；选中项增加白色渐变高光底、描边和轻投影 |
| 收缩态主页按钮 | 64×64 圆形玻璃 FAB，固定在左下角；按压缩放至 0.965 |
| 事件时间胶囊 | 深色玻璃：iOS 26+ 使用 `Glass.tint(Color.black.opacity(0.38))`，旧系统使用黑色半透明底；白色低透明描边保证缩略图上的文字对比度 |
| 消息/设置卡片 | 半透明玻璃卡；设置行图标使用更小的玻璃底，行按压只做轻微缩放和透明度反馈 |
| 页面背景 | 浅蓝灰底 + 蓝/紫/青低饱和环境光，让玻璃模糊有可折射的色彩层次 |

关键尺寸：搜索栏展开 54pt、收缩 44pt；底栏展开高 64pt、圆角 30pt；卡片圆角 26pt；控件圆角 20pt；收缩 FAB 直径 64pt。

## 工程结构

```text
Sources/MenkouUIPrototype/   # 14 个 SwiftUI 源文件
MenkouUIPrototype.xcodeproj/ # 可直接用 Xcode 打开的工程
Info.plist                   # Bundle 配置
tools/generate_xcode_project.py  # 确定性重建工程
tools/build_macos.sh         # macOS 本地构建脚本
.github/workflows/swiftui-build.yml  # GitHub Actions 模拟器构建
```

## GitHub Actions

工作流在 `macos-latest` Runner 上执行：

1. 重新生成 Xcode 工程；
2. 输出 Xcode 与 Swift 版本；
3. 以 `generic/platform=iOS Simulator` 构建 Debug 版本；
4. 失败时把 `error:` 行输出为注解，便于定位。

`glassEffect` 仅在 iOS 26.0+ 生效；旧系统自动回退到 `ultraThinMaterial`。CI 只验证编译，不验证渲染；模拟器运行效果与真机表现仍需人工确认。

## 已修复的编译问题

- `menkouGlass` 原在 `@ViewBuilder` 内给 `var glass` 赋值，结果构建器把赋值语句当成 `View`，报 `type '()' cannot conform to 'View'`；已把 `Glass` 配置提取为独立函数 `menkouGlassStyle(interactive:dark:)`。
- 旧系统回退分支原使用 `dark ? Color.black.opacity(0.42) : .ultraThinMaterial` 三元表达式，`Color` 与 `Material` 类型不一致；已改为 `if dark { ... } else { ... }` 分支。

## Apple 文档工具说明

`apple-doc-mcp` 安装路径位于 Windows 环境：`D:\doubao\tools\apple-doc-mcp`。当前 Linux VM 无法访问该路径。

## 下一步

- 在模拟器/真机运行，验证液态玻璃渲染、底栏手势与搜索栏联动；
- 接入真实门锁视频、事件列表、访客密码和设备管理路由。
