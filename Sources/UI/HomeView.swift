import SwiftUI

/// 首页：已添加应用、安装检测状态与适配状态。
struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var store: ConfigStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("液态玻璃视觉增强", systemImage: "sparkles")
                            .font(.headline)
                        Text("Glassify 在本机为抖音、微信的界面建模并渲染液态玻璃预览，参数可调。普通签名下无法把效果注入原 App，原因与可行路线见「适配」页。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("已添加应用") {
                    ForEach(AdapterRegistry.all, id: \.id) { adapter in
                        NavigationLink {
                            AppDetailView(adapter: adapter)
                        } label: {
                            appRow(adapter)
                        }
                    }
                }

                Section {
                    Button {
                        appState.refreshDetection()
                    } label: {
                        Label("重新检测安装状态", systemImage: "arrow.clockwise")
                    }
                    if let last = appState.lastDetection {
                        Text("上次检测：\(last.formatted(date: .omitted, time: .standard))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } footer: {
                    Text("安装状态通过 URL Scheme 检测；检测不到时如实显示「未检测到」，不会猜测。")
                }
            }
            .navigationTitle("Glassify")
        }
    }

    @ViewBuilder
    private func appRow(_ adapter: any AppAdapter) -> some View {
        let installed = appState.isInstalled(adapter)
        let enabled = store.isEnabled(adapter.id)
        HStack(spacing: 12) {
            AppBadge(adapter: adapter)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(adapter.name)
                        .font(.headline)
                    if !enabled {
                        StatusPill(text: "已停用", color: .orange)
                    }
                }
                Text(installed ? "已检测到安装" : "未检测到安装")
                    .font(.caption)
                    .foregroundStyle(installed ? Color.green : Color.secondary)
                Text("适配状态：预览可用 · 真机注入不可用（普通签名）")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
