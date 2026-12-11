import SwiftUI

/// Liquid Glass 组件库展示区：每个组件都是活的，绑定当前选中应用的
/// GlassConfig，改参数立刻变化并持久保存；按钮、工具栏、悬浮控件
/// 执行真实动作（保存配置、切换目标应用、重新检测、打开原 App）。
///
/// 边界：组件只在 Glassify 界面内渲染运行，不注入抖音 / 微信；
/// 三种能力区分与分级见适配中心与 docs/WCLAB-RESEARCH.md。
struct ComponentShowcaseView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var store: ConfigStore

    @State private var selectedAdapterID: String = "douyin"
    @State private var config: GlassConfig = .standard
    @State private var searchText: String = ""
    @State private var section: String = "surfaces"
    @State private var sheetPresented: Bool = false
    @State private var savedNote: String? = nil

    private var adapter: any AppAdapter {
        AdapterRegistry.adapter(for: selectedAdapterID) ?? DouyinAdapter()
    }

    private var filteredSurfaces: [AdapterSurface] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        if query.isEmpty {
            return adapter.surfaces
        }
        return adapter.surfaces.filter { surface in
            surface.title.contains(query) || surface.note.contains(query)
        }
    }

    var body: some View {
        ZStack {
            PreviewBackdrop()
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: GlassifyTokens.spacingL) {
                    GlassifyGlassNavigationBar(
                        title: "\(adapter.name) · 组件库",
                        config: config,
                        leadingSymbol: "arrow.triangle.2.circlepath",
                        leadingAction: { switchAdapter() },
                        trailingSymbol: "slider.horizontal.3",
                        trailingAction: { sheetPresented = true }
                    )

                    GlassifyGlassTabBar(
                        items: [
                            GlassifyGlassTabItem(id: "surfaces", title: "界面", systemImage: "rectangle.stack"),
                            GlassifyGlassTabItem(id: "params", title: "参数", systemImage: "slider.horizontal.3"),
                            GlassifyGlassTabItem(id: "about", title: "说明", systemImage: "info.circle")
                        ],
                        selection: $section,
                        config: config
                    )

                    sectionContent

                    GlassifyGlassToolbar(items: toolbarItems, config: config)

                    Text("组件在 Glassify 内真实运行，绑定\(adapter.name)的玻璃参数；不注入原 App。分级：组件库已实现（真机待验证），透镜滑动与悬浮变形为实验性（真机待验证）。")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, GlassifyTokens.spacingS)
                }
                .padding(GlassifyTokens.spacingL)
                .padding(.bottom, 90)
            }
        }
        .navigationTitle("组件库")
        .navigationBarTitleDisplayMode(.inline)
        .overlay(alignment: .bottomTrailing) {
            GlassifyGlassFloatingControl(items: floatingItems, config: config)
                .padding(.trailing, GlassifyTokens.spacingL)
                .padding(.bottom, GlassifyTokens.spacingL)
        }
        .glassifyGlassSheet(isPresented: $sheetPresented, title: "\(adapter.name)玻璃参数", config: config) {
            sheetContent
        }
        .onAppear {
            config = store.config(for: selectedAdapterID)
        }
        .onChange(of: selectedAdapterID) { newID in
            config = store.config(for: newID)
            searchText = ""
        }
        .onChange(of: config) { newConfig in
            store.update(newConfig, for: selectedAdapterID)
        }
    }

    // MARK: 分区内容（由 TabBar 真实切换）

    @ViewBuilder
    private var sectionContent: some View {
        switch section {
        case "params":
            paramsSection
        case "about":
            aboutSection
        default:
            surfacesSection
        }
    }

    private var surfacesSection: some View {
        VStack(spacing: GlassifyTokens.spacingM) {
            GlassifyGlassSearchBar(text: $searchText,
                                   prompt: "搜索\(adapter.name)界面",
                                   config: config)
            GlassifyGlassPanel(config: config, title: "\(adapter.name)界面清单（\(filteredSurfaces.count)）") {
                if filteredSurfaces.isEmpty {
                    Text("没有匹配「\(searchText)」的界面。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: 0) {
                        ForEach(filteredSurfaces) { surface in
                            HStack(spacing: GlassifyTokens.spacingM) {
                                Image(systemName: surface.symbol)
                                    .font(.system(size: 16, weight: .semibold))
                                    .frame(width: 28)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(surface.title)
                                        .font(.subheadline.weight(.medium))
                                    Text(surface.note)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 8)
                            if surface.id != filteredSurfaces.last?.id {
                                Divider()
                            }
                        }
                    }
                }
            }
        }
    }

    private var paramsSection: some View {
        VStack(spacing: GlassifyTokens.spacingM) {
            GlassifyGlassPanel(config: config, title: "快速参数（改动即时作用于全部组件）") {
                VStack(spacing: GlassifyTokens.spacingM) {
                    quickSlider(title: "高光强度", value: $config.highlight, range: 0...1)
                    quickSlider(title: "边缘折射", value: $config.refraction, range: 0...1)
                    quickSlider(title: "圆角", value: $config.cornerRadius, range: 0...40)
                }
            }
            HStack(spacing: GlassifyTokens.spacingM) {
                GlassifyGlassButton(title: "保存参数",
                                    systemImage: "checkmark",
                                    config: config,
                                    prominent: true) {
                    store.update(config, for: selectedAdapterID)
                    appState.diagnostics.log("组件库：已保存\(adapter.name)玻璃参数")
                    savedNote = "已保存\(adapter.name)参数"
                }
                GlassifyGlassButton(title: "恢复默认",
                                    systemImage: "arrow.counterclockwise",
                                    config: config) {
                    config = .standard
                    savedNote = "已恢复默认参数"
                }
            }
            if let savedNote {
                Text(savedNote)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .glassComponentSurface(config, shape: .capsule)
            }
        }
    }

    private var aboutSection: some View {
        GlassifyGlassPanel(config: config, title: "组件与能力说明") {
            VStack(alignment: .leading, spacing: GlassifyTokens.spacingS) {
                aboutRow("官方 API", "iOS 26+ 使用 glassEffect、GlassEffectContainer、glassEffectID、glassEffectTransition 与 Glass.interactive()；iOS 17–25 为材质回退，不是官方 Liquid Glass。")
                aboutRow("参数绑定", "全部组件绑定当前选中应用的 GlassConfig，开关、透明度、模糊、高光、折射、圆角、材质风格都真实影响渲染。")
                aboutRow("能力边界", "组件只在 Glassify 内运行。让原版抖音 / 微信加载并渲染这套组件，在 iOS 27.0.1 普通签名下不可实现，障碍与论证见 docs/WCLAB-RESEARCH.md。")
            }
        }
    }

    private func aboutRow(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.subheadline.weight(.semibold))
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: Sheet 内容（真实设置项）

    private var sheetContent: some View {
        VStack(alignment: .leading, spacing: GlassifyTokens.spacingM) {
            Toggle("液态玻璃效果", isOn: $config.enabled)
                .font(.subheadline.weight(.medium))
            Picker("材质风格", selection: $config.style) {
                ForEach(GlassMaterialStyle.allCases) { style in
                    Text(style.title).tag(style)
                }
            }
            .pickerStyle(.segmented)
            .disabled(!config.enabled)
            quickSlider(title: "玻璃透明度", value: $config.opacity, range: 0.15...1.0)
                .disabled(!config.enabled)
            quickSlider(title: "背景模糊", value: $config.blur, range: 0...40)
                .disabled(!config.enabled)
            Text("参数自动保存到\(adapter.name)的配置，与效果设置页共用同一份。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: 真实动作

    private var toolbarItems: [GlassifyGlassToolbarItem] {
        [
            GlassifyGlassToolbarItem(id: "detect", title: "重新检测", systemImage: "arrow.clockwise") {
                appState.refreshDetection()
            },
            GlassifyGlassToolbarItem(id: "open", title: "打开\(adapter.name)", systemImage: "arrow.up.forward.app") {
                appState.openAdapter(adapter)
            },
            GlassifyGlassToolbarItem(id: "sheet", title: "参数面板", systemImage: "slider.horizontal.3") {
                sheetPresented = true
            }
        ]
    }

    private var floatingItems: [GlassifyGlassFloatingItem] {
        [
            GlassifyGlassFloatingItem(id: "switch", title: "切换目标应用", systemImage: "arrow.triangle.2.circlepath") {
                switchAdapter()
            },
            GlassifyGlassFloatingItem(id: "reset", title: "恢复默认参数", systemImage: "arrow.counterclockwise") {
                config = .standard
                savedNote = "已恢复默认参数"
            },
            GlassifyGlassFloatingItem(id: "open", title: "打开\(adapter.name)", systemImage: "arrow.up.forward.app") {
                appState.openAdapter(adapter)
            }
        ]
    }

    private func switchAdapter() {
        let next = AdapterRegistry.all.first { $0.id != selectedAdapterID }
        if let next {
            selectedAdapterID = next.id
            savedNote = nil
            appState.diagnostics.log("组件库：切换目标应用为\(next.name)")
        }
    }

    private func quickSlider(title: String,
                             value: Binding<Double>,
                             range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.subheadline)
                Spacer()
                Text("\(Int(value.wrappedValue * (range.upperBound > 1 ? 1 : 100)))\(range.upperBound > 1 ? "" : "%")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: value, in: range)
        }
    }
}
