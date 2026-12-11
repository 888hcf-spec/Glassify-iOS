# 更新日志

## v1.0.0 — 2026-12-11

首个正式版。Glassify 是液态玻璃视觉增强的配置与预览工具；普通签名下无法把效果注入抖音 / 微信本身，边界与论证见 docs/FEASIBILITY.md。

### 新增

- 首页：已添加应用（抖音、微信）、URL Scheme 安装检测与适配状态，一键重新检测，检测不到如实显示。
- 应用管理：启用 / 停用适配、打开原 App、效果设置与详情入口。
- 应用详情：基本信息（版本无法读取如实标注）、每 App 6 个界面的建模预览。
  - 抖音：底部导航栏、顶部导航区域、评论面板、个人主页、搜索页面、弹出菜单。
  - 微信：底部导航栏、顶部导航栏、聊天工具栏、弹出菜单、个人资料页、设置页面。
- 效果设置：每 App 独立玻璃参数（开关、材质风格、透明度、背景模糊、高光、边缘折射、圆角），实时作用于预览渲染层并持久保存。
- GlassEngine：iOS 26+ 原生 Liquid Glass（glassEffect、GlassEffectContainer），iOS 17–25 系统材质回退，参数语义一致。
- 官方 Liquid Glass 组件库：GlassifyGlassButton / NavigationBar / TabBar / Panel / Sheet / Toolbar / SearchBar / FloatingControl，真实可交互并绑定玻璃参数；iOS 26+ 用 glassEffect、GlassEffectContainer、glassEffectID、glassEffectTransition(.matchedGeometry)、Glass.interactive()，旧系统材质回退（非官方玻璃）。适配中心进入组件库展示区，效果设置页目标切换改用组件 TabBar。
- 适配中心：功能支持矩阵、三种能力区分、功能分级（已实现 / 实验性 / 不可实现）+ 四种运行环境能力对照。
- 设置：版本信息、配置备份导出 / 导入（JSON）、环境与能力诊断与事件日志。
- 原创玻璃晶体应用图标。
- 技术可行性报告 docs/FEASIBILITY.md、WCLab 原理研究报告 docs/WCLAB-RESEARCH.md、抖音 / 微信跨应用适配分析 docs/ADAPTER-DOUYIN.md 与 docs/ADAPTER-WECHAT.md。

### 已知限制

- 真机注入改抖音 / 微信 UI、悬浮层覆盖、读取原 App 版本与容器文件：普通签名下不可实现，未做也不假装已做，原因见可行性报告与 WCLab 研究报告。
- 组件库透镜滑动与悬浮控件变形为实验性（官方 API 变形，真机待验证）；全部功能尚未真机测试，不标注已验证。
- 预览为按公开界面结构建模的示意渲染，不读取目标 App 数据，不改变原 App 外观。
- 未签名 IPA 需用全能签等工具自签安装；免费签名 7 天过期。
