import SwiftUI

/// 效果设置：为每个目标 App 独立调玻璃参数，预览实时变化并自动保存。
struct EffectsView: View {
    let initialAdapterID: String

    @EnvironmentObject private var store: ConfigStore
    @State private var selectedID: String
    @State private var config: GlassConfig = .standard

    init(initialAdapterID: String = "douyin") {
        self.initialAdapterID = initialAdapterID
        _selectedID = State(initialValue: initialAdapterID)
    }

    private var adapter: any AppAdapter {
        AdapterRegistry.adapter(for: selectedID) ?? DouyinAdapter()
    }

    var body: some View {
        VStack(spacing: 0) {
            RepresentativePreview(adapter: adapter, config: config)
                .frame(height: 300)
                .padding(.horizontal, 16)
                .padding(.top, 12)

            Form {
                Section {
                    // 目标应用切换使用自研组件库的玻璃 TabBar（选中透镜滑动），
                    // 与当前应用的 GlassConfig 绑定，切换真实改变下方参数与预览。
                    GlassifyGlassTabBar(
                        items: AdapterRegistry.all.map { item in
                            GlassifyGlassTabItem(id: item.id, title: item.name, systemImage: item.badgeSymbol)
                        },
                        selection: $selectedID,
                        config: config
                    )
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
                } footer: {
                    Text("每个应用保存一份独立参数。参数真实作用于上方 Glassify 内的预览渲染层；普通签名下无法应用到原 App 本身。")
                }

                Section("玻璃参数") {
                    Toggle("液态玻璃效果", isOn: $config.enabled)

                    Group {
                        Picker("材质风格", selection: $config.style) {
                            ForEach(GlassMaterialStyle.allCases) { style in
                                Text(style.title).tag(style)
                            }
                        }
                        .pickerStyle(.segmented)
                        Text(config.style.note)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        parameterSlider(title: "玻璃透明度",
                                        value: $config.opacity,
                                        range: 0.15...1.0,
                                        display: "\(Int((1 - config.opacity) * 100))% 透光")
                        parameterSlider(title: "背景模糊",
                                        value: $config.blur,
                                        range: 0...40,
                                        display: "\(Int(config.blur))")
                        parameterSlider(title: "高光强度",
                                        value: $config.highlight,
                                        range: 0...1,
                                        display: "\(Int(config.highlight * 100))%")
                        parameterSlider(title: "边缘折射",
                                        value: $config.refraction,
                                        range: 0...1,
                                        display: "\(Int(config.refraction * 100))%")
                        parameterSlider(title: "圆角",
                                        value: $config.cornerRadius,
                                        range: 0...40,
                                        display: "\(Int(config.cornerRadius)) pt")
                    }
                    .disabled(!config.enabled)
                }

                Section {
                    Button("恢复默认参数", role: .destructive) {
                        config = .standard
                    }
                } footer: {
                    Text("修改会自动保存，下次打开仍在；也可以在设置页导出备份。")
                }
            }
        }
        .navigationTitle("效果设置")
        .onAppear {
            config = store.config(for: selectedID)
        }
        .onChange(of: selectedID) { newID in
            config = store.config(for: newID)
        }
        .onChange(of: config) { newConfig in
            store.update(newConfig, for: selectedID)
        }
    }

    private func parameterSlider(title: String,
                                 value: Binding<Double>,
                                 range: ClosedRange<Double>,
                                 display: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(display)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: value, in: range)
        }
        .padding(.vertical, 2)
    }
}
