# 参与 Glassify

欢迎提交 Issue 与 Pull Request。几条约定：

- **诚实边界优先**：不加入假按钮、模拟注入成功提示，或把普通签名下不可实现的功能标记为已完成。涉及跨 App 能力的改动，请先对照 `docs/FEASIBILITY.md` 的结论；若结论需要修正，请附可验证的依据（官方文档或实测）。
- **新增目标 App**：在 `Sources/AppAdapters/` 写一个符合 `AppAdapter` 协议的类型并注册到 `AdapterRegistry`；预览界面用 SF Symbols 建模，不使用目标 App 的商标图形，不读取其数据。记得把 URL Scheme 同时写进 `Sources/Info.plist` 的 `LSApplicationQueriesSchemes`。
- **玻璃渲染**：所有 `glassEffect` 调用必须用 `if #available(iOS 26.0, *)` 包裹并提供 iOS 17–25 回退；参数语义在两条路径保持一致。
- **构建**：工程由 XcodeGen 从 `project.yml` 生成，CI 在 GitHub Actions（macOS + Xcode 26）编译未签名 IPA。提交前请确保本地能编译通过。
