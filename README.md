# Glassify

iOS 液态玻璃视觉增强的**配置与预览工具**：为抖音、微信的界面建模渲染 Liquid Glass 效果，参数可调、可保存、可备份，并如实说明普通签名下跨 App 改界面的能力边界。

> 重要口径：普通签名（全能签自装）下，任何 App 都无法把玻璃效果注入抖音 / 微信本身，也无法在它们之上盖悬浮层——这是 iOS 沙盒与代码签名的根本限制。Glassify 不伪造注入、不模拟成功；它真实做到的是本机预览、参数配置、安装检测与打开原 App、能力诊断。完整论证见 [docs/FEASIBILITY.md](docs/FEASIBILITY.md)。

## 功能

- **首页**：已添加应用（抖音、微信）、安装检测状态、适配状态，一键重新检测。
- **应用管理**：启用 / 停用每个适配、打开原 App、进入效果设置与详情。
- **应用详情**：基本信息（版本等读不到的项如实标注「无法读取（沙盒限制）」）、6 个界面的建模预览入口。
  - 抖音：底部导航栏、顶部导航区域、评论面板、个人主页、搜索页面、弹出菜单。
  - 微信：底部导航栏、顶部导航栏、聊天工具栏、弹出菜单、个人资料页、设置页面。
- **效果设置**：每个应用一份独立玻璃参数——开关、材质风格（常规 / 清透 / 染色）、玻璃透明度、背景模糊、高光强度、边缘折射、圆角。参数实时作用于预览渲染层并自动保存；目标应用切换使用自研组件库的玻璃 TabBar。
- **Liquid Glass 组件库**（适配中心进入）：自研可复用组件，全部真实可交互并绑定当前应用的玻璃参数——`GlassifyGlassButton`、`GlassifyGlassNavigationBar`、`GlassifyGlassTabBar`（选中透镜滑动）、`GlassifyGlassPanel`、`GlassifyGlassSheet`、`GlassifyGlassToolbar`、`GlassifyGlassSearchBar`（真实过滤界面清单）、`GlassifyGlassFloatingControl`（展开变形、真实动作）。iOS 26+ 使用苹果官方 Liquid Glass API，iOS 17–25 为材质回退（不是官方玻璃，见兼容性表）。组件只在 Glassify 界面内运行，不注入原 App。
- **适配中心**：组件库入口、三种能力区分（访问文件 / 应用外部配置 / 加载自研 UI）、功能分级（已实现 / 实验性 / 不可实现）、每个应用的功能支持矩阵、四种运行环境（普通签名 / App Groups / TrollStore / 越狱）能力对照。
- **设置**：版本信息、配置备份导出 / 导入（JSON）、环境与能力诊断（设备、iOS 版本、原生玻璃 API 可用性、URL Scheme 检测结果、环境判定与依据、事件日志）。

界面使用 Apple 官方 SwiftUI API；iOS 26+ 使用原生 Liquid Glass（`glassEffect`、`GlassEffectContainer`），iOS 17–25 使用系统材质回退。深色 / 浅色模式均适配，重点兼容 iPhone 13。

## 安装

1. 在 Releases 下载 `Glassify-iOS-v1.0.0.ipa`（未签名 IPA）。
2. 用全能签等自签工具导入并签名安装（免费 Apple ID 签名有效期 7 天，过期需重新签名；重签不丢配置）。
3. 首次打开后，首页会自动检测抖音 / 微信是否安装；检测不到会如实显示「未检测到」。

详细步骤见 [INSTALL.md](INSTALL.md)。

## 功能分级（诚实清单）

分级口径：**已验证**只给真正验证过的；当前全部功能尚未真机测试，
已实现的统一标注真机待验证，不冒充已验证。

| 功能 | 分级 | 说明 |
| --- | --- | --- |
| 官方 Liquid Glass 组件库（8 个组件） | 已实现 | iOS 26+ 官方 API；旧系统材质回退。真机待验证 |
| TabBar 透镜滑动 / 悬浮控件变形 | 实验性 | `glassEffectID` + matchedGeometry 官方变形，行为真机待验证 |
| 自己界面原生 Liquid Glass（iOS 26+） | 已实现 | `glassEffect` + `GlassEffectContainer`，旧系统材质回退。真机待验证 |
| 抖音 / 微信界面建模预览 | 已实现 | 各 6 个界面，Glassify 内渲染，标注「不改变原 App」。真机待验证 |
| 独立玻璃参数 + 持久保存 | 已实现 | 参数真实作用于预览与组件渲染层。真机待验证 |
| 检测安装 / 打开原 App | 已实现 | URL Scheme；检测不到如实显示。真机待验证 |
| 配置备份 / 恢复 | 已实现 | JSON 导出（分享表）/ 导入（文件选择器）。真机待验证 |
| 环境与能力诊断 + 日志 | 已实现 | 公开 API 实际结果，不猜测。真机待验证 |
| 读取原 App 版本 / 图标 | 不可实现 | 沙盒限制，普通 App 读不到 |
| 访问原 App 容器文件 | 不可实现 | 普通签名无此权限；逃逸路线不做；文件访问也不等于界面修改 |
| 让原 App 应用外部玻璃配置 | 不可实现 | 抖音 / 微信无玻璃材质配置项，改配置改不出 Liquid Glass |
| 让原 App 加载并渲染自研 UI 组件 | 不可实现 | 无注入点、无官方 UI 扩展点；代码签名 / AMFI 禁止 |
| 悬浮层覆盖原 App | 不可实现 | iOS 无系统级悬浮窗 API；画中画只支持视频 |

三种能力（访问文件 / 应用外部配置 / 加载自研 UI）严格区分，
论证见 [docs/WCLAB-RESEARCH.md](docs/WCLAB-RESEARCH.md)；
抖音、微信逐项适配分析见 [docs/ADAPTER-DOUYIN.md](docs/ADAPTER-DOUYIN.md)、
[docs/ADAPTER-WECHAT.md](docs/ADAPTER-WECHAT.md)；
总体可行性见 [docs/FEASIBILITY.md](docs/FEASIBILITY.md)。

## iOS 版本兼容性

目标环境 iPhone 13 / iOS 27.0.1，走官方 Liquid Glass 路径。
组件库使用的官方 API 与最低系统版本：

| 官方 API | 最低系统 | 用途 |
| --- | --- | --- |
| `glassEffect(_:in:)` | iOS 26.0 | 组件玻璃表面（胶囊 / 圆形 / 圆角矩形） |
| `Glass.regular` / `Glass.clear` / `tint(_:)` | iOS 26.0 | 材质风格与染色 |
| `Glass.interactive()` | iOS 26.0 | 按钮、工具栏、透镜的按压形变反馈 |
| `GlassEffectContainer` | iOS 26.0 | 工具栏、TabBar、悬浮控件成组融合渲染 |
| `glassEffectID(_:in:)` | iOS 26.0 | TabBar 透镜与悬浮控件的变形标识 |
| `glassEffectTransition(.matchedGeometry)` | iOS 26.0 | 透镜滑动与悬浮展开的官方变形过渡 |

| 系统 | 渲染路径 | 说明 |
| --- | --- | --- |
| iOS 26+（含目标环境 27.0.1） | 官方 Liquid Glass | 上表 API 全参数映射 |
| iOS 17–25 | 材质回退 | `ultraThinMaterial` 等 + 高光 / 边缘描边 + matchedGeometryEffect；**回退不是官方 Liquid Glass**，仅保持布局与交互一致 |
| iOS 16 及以下 | 不支持 | 最低部署目标 iOS 17.0 |

若某个 API 在目标 SDK 中签名不同，以 SDK 实际为准修正并记录，不虚构支持情况。

目标设备 iPhone（重点 iPhone 13）。编译使用 Xcode 26 / iOS 26 SDK（GitHub Actions macOS Runner），产物为未签名 IPA，需自签安装；没有 Apple 开发者证书时不伪造已签名产物。

## 项目结构

```
Sources/
  GlassifyApp.swift        入口（五页导航）
  Core/                    模型与全局状态
  GlassEngine/             玻璃参数映射 + 官方 Liquid Glass 组件库
  AppAdapters/             AppAdapter 协议、抖音/微信适配、预览渲染
  Permissions/             环境与能力检测
  Storage/                 配置持久化与备份恢复
  Diagnostics/             诊断日志
  UI/                      首页 / 应用 / 效果 / 适配 / 设置 / 详情 / 诊断 / 组件库
docs/FEASIBILITY.md        技术可行性报告
docs/WCLAB-RESEARCH.md     WCLab / worse_query 原理研究报告
docs/ADAPTER-DOUYIN.md     抖音跨应用适配分析
docs/ADAPTER-WECHAT.md     微信跨应用适配分析
```

新增目标 App：写一个符合 `AppAdapter` 协议的类型并注册到 `AdapterRegistry`，管理页、效果页、适配中心会自动包含它。

## 开发与构建

- 工程由 XcodeGen 从 `project.yml` 生成；GitHub Actions（`.github/workflows/build-ipa.yml`）在 macOS Runner 上用 Xcode 26 编译并打包未签名 IPA，`publish-release.yml` 发布 Release 并附 IPA。
- 本地构建需要 Mac + Xcode 26 + XcodeGen：`xcodegen generate` 后打开 `Glassify.xcodeproj`。

## 许可

MIT，见 [LICENSE](LICENSE)。预览界面为按公开布局结构建模的示意渲染，图标全部使用 SF Symbols，不包含抖音 / 微信的商标图形与任何用户数据。
