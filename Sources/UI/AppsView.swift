import SwiftUI

/// 应用管理：启用 / 停用适配、打开原 App、进入效果设置与详情。
struct AppsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var store: ConfigStore

    var body: some View {
        NavigationStack {
            List {
                ForEach(AdapterRegistry.all, id: \.id) { adapter in
                    Section {
                        HStack(spacing: 12) {
                            AppBadge(adapter: adapter)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(adapter.name)
                                    .font(.headline)
                                Text(appState.isInstalled(adapter) ? "已检测到安装" : "未检测到安装")
                                    .font(.caption)
                                    .foregroundStyle(appState.isInstalled(adapter) ? Color.green : Color.secondary)
                            }
                            Spacer()
                            Toggle("启用适配", isOn: enabledBinding(adapter))
                                .labelsHidden()
                        }
                        .padding(.vertical, 2)

                        Button {
                            appState.openAdapter(adapter)
                        } label: {
                            Label("打开\(adapter.name)", systemImage: "arrow.up.forward.app")
                        }
                        .disabled(!appState.isInstalled(adapter))

                        NavigationLink {
                            EffectsView(initialAdapterID: adapter.id)
                        } label: {
                            Label("效果设置", systemImage: "slider.horizontal.3")
                        }

                        NavigationLink {
                            AppDetailView(adapter: adapter)
                        } label: {
                            Label("应用详情与界面预览", systemImage: "rectangle.on.rectangle")
                        }
                    } footer: {
                        if !appState.isInstalled(adapter) {
                            Text("未检测到\(adapter.name)，「打开」不可用。安装后点首页的重新检测即可。")
                        }
                    }
                }

                Section {
                    Text("后续新增目标 App 时，只需增加一个 Adapter 模块并注册，管理页会自动出现。当前首发适配：抖音、微信。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("应用管理")
        }
    }

    private func enabledBinding(_ adapter: any AppAdapter) -> Binding<Bool> {
        Binding(
            get: { store.isEnabled(adapter.id) },
            set: { store.setEnabled($0, for: adapter.id) }
        )
    }
}
