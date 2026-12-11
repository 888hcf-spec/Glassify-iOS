import SwiftUI

/// 应用详情：基本信息（如实标注读不到的项）、适配状态、界面预览入口。
struct AppDetailView: View {
    let adapter: any AppAdapter

    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var store: ConfigStore

    var body: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    AppBadge(adapter: adapter, size: 64)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(adapter.name)
                            .font(.title3.weight(.bold))
                        Text(adapter.englishName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(appState.isInstalled(adapter) ? "已检测到安装" : "未检测到安装")
                            .font(.caption)
                            .foregroundStyle(appState.isInstalled(adapter) ? Color.green : Color.secondary)
                    }
                }
                .padding(.vertical, 4)

                LabeledContent("版本", value: "无法读取（沙盒限制）")
                LabeledContent("图标", value: "Glassify 自绘徽章（非原 App 图标）")
                LabeledContent("适配状态", value: "预览可用 · 真机注入不可用")
            } footer: {
                Text(adapter.capabilityNote)
            }

            Section("界面预览") {
                ForEach(adapter.surfaces) { surface in
                    NavigationLink {
                        SurfaceDetailView(adapter: adapter, surface: surface)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: surface.symbol)
                                .frame(width: 26)
                                .foregroundStyle(.tint)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(surface.title)
                                Text(surface.note)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            Section {
                NavigationLink {
                    EffectsView(initialAdapterID: adapter.id)
                } label: {
                    Label("效果设置", systemImage: "slider.horizontal.3")
                }
                Button {
                    appState.openAdapter(adapter)
                } label: {
                    Label("打开\(adapter.name)", systemImage: "arrow.up.forward.app")
                }
                .disabled(!appState.isInstalled(adapter))
            }
        }
        .navigationTitle(adapter.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// 单个界面的大图预览（使用该 App 当前保存的玻璃参数）。
struct SurfaceDetailView: View {
    let adapter: any AppAdapter
    let surface: AdapterSurface

    @EnvironmentObject private var store: ConfigStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SurfacePreviewView(adapter: adapter, surface: surface, config: store.config(for: adapter.id))
                    .frame(height: 520)

                VStack(alignment: .leading, spacing: 6) {
                    Text(surface.title)
                        .font(.headline)
                    Text(surface.note)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("这是按\(adapter.name)公开界面结构在 Glassify 内建模渲染的预览，使用当前保存的玻璃参数。普通签名下无法把同样的效果画到\(adapter.name)本身的界面上。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                NavigationLink {
                    EffectsView(initialAdapterID: adapter.id)
                } label: {
                    Label("调整玻璃参数", systemImage: "slider.horizontal.3")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(16)
        }
        .navigationTitle(surface.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
