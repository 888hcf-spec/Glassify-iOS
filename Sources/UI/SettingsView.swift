import SwiftUI
import UniformTypeIdentifiers

/// 设置：版本信息、配置备份恢复、诊断入口与关于。
struct SettingsView: View {
    @EnvironmentObject private var store: ConfigStore
    @EnvironmentObject private var diagnostics: DiagnosticsLog

    @State private var showImporter = false
    @State private var exportURL: URL?
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            List {
                Section("关于") {
                    LabeledContent("应用", value: "Glassify")
                    LabeledContent("版本", value: "1.0.0（build 1）")
                    LabeledContent("定位", value: "液态玻璃视觉增强配置与预览工具")
                    Text("Glassify 在本机建模预览抖音、微信界面的液态玻璃效果并管理参数。普通签名下无法把效果注入原 App，原因见「适配」页与仓库 docs/FEASIBILITY.md。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button {
                        exportBackup()
                    } label: {
                        Label("导出配置备份（JSON）", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        showImporter = true
                    } label: {
                        Label("导入配置备份", systemImage: "square.and.arrow.down")
                    }
                } header: {
                    Text("配置备份")
                } footer: {
                    Text("备份包含每个应用的玻璃参数与适配启用状态，不包含任何账号或隐私数据。")
                }

                Section("诊断") {
                    NavigationLink {
                        DiagnosticsView()
                    } label: {
                        Label("环境与能力诊断", systemImage: "stethoscope")
                    }
                }

                Section("开发者信息") {
                    LabeledContent("项目仓库", value: "Glassify-iOS（GitHub）")
                    LabeledContent("可行性报告", value: "docs/FEASIBILITY.md")
                    LabeledContent("开源许可", value: "MIT")
                }
            }
            .navigationTitle("设置")
            .fileImporter(isPresented: $showImporter,
                          allowedContentTypes: [.json],
                          allowsMultipleSelection: false) { result in
                handleImport(result)
            }
            .sheet(item: $exportURL) { url in
                ShareSheet(items: [url])
            }
            .alert("提示", isPresented: alertBinding) {
                Button("好", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }

    private func exportBackup() {
        do {
            let data = try store.exportData()
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("glassify-config-backup.json")
            try data.write(to: url, options: .atomic)
            exportURL = url
            diagnostics.log("已导出配置备份（\(data.count) 字节）")
        } catch {
            alertMessage = "导出失败：\(error.localizedDescription)"
            diagnostics.log("导出配置备份失败：\(error.localizedDescription)")
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            alertMessage = "导入失败：\(error.localizedDescription)"
            diagnostics.log("导入配置备份失败：\(error.localizedDescription)")
        case .success(let urls):
            guard let url = urls.first else {
                alertMessage = "导入失败：没有选中文件。"
                diagnostics.log("导入配置备份失败：没有选中文件")
                return
            }
            let accessing = url.startAccessingSecurityScopedResource()
            defer {
                if accessing {
                    url.stopAccessingSecurityScopedResource()
                }
            }
            do {
                let data = try Data(contentsOf: url)
                try store.importData(data)
                alertMessage = "导入成功，玻璃参数已恢复。"
                diagnostics.log("已导入配置备份并生效")
            } catch {
                alertMessage = "导入失败：\(error.localizedDescription)"
                diagnostics.log("导入配置备份失败：\(error.localizedDescription)")
            }
        }
    }
}

/// 让 URL 可用作 sheet(item:) 的 Identifiable。
extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}
