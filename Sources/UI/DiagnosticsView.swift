import SwiftUI

/// 诊断：设备、系统、玻璃 API 可用性、URL Scheme 检测结果、
/// 环境判定与依据、事件日志。全部来自公开 API 的实际结果。
struct DiagnosticsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var diagnostics: DiagnosticsLog

    private var report: EnvironmentReport {
        EnvironmentCheck.report()
    }

    var body: some View {
        List {
            Section("设备与系统") {
                LabeledContent("设备", value: report.deviceModel)
                LabeledContent("型号标识", value: report.deviceIdentifier)
                LabeledContent("iOS 版本", value: report.iosVersion)
                LabeledContent("原生 Liquid Glass API",
                               value: report.glassEffectAvailable ? "可用（iOS 26+ glassEffect）" : "不可用（使用系统材质回退）")
            }

            Section("运行环境判定") {
                LabeledContent("判定", value: report.environmentName)
                Text(report.environmentBasis)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("目标 App 检测（URL Scheme）") {
                ForEach(AdapterRegistry.all, id: \.id) { adapter in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(adapter.name)
                            Text(adapter.urlSchemes.joined(separator: "、"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        StatusPill(text: appState.isInstalled(adapter) ? "已检测到" : "未检测到",
                                   color: appState.isInstalled(adapter) ? .green : .secondary)
                    }
                }
                Button {
                    appState.refreshDetection()
                } label: {
                    Label("重新检测", systemImage: "arrow.clockwise")
                }
                if let last = appState.lastDetection {
                    Text("上次检测：\(last.formatted(date: .omitted, time: .standard))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("事件日志") {
                if diagnostics.entries.isEmpty {
                    Text("暂无记录")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(diagnostics.entries) { entry in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.message)
                                .font(.subheadline)
                            Text(entry.time.formatted(date: .omitted, time: .standard))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                    Button("清空日志", role: .destructive) {
                        diagnostics.clear()
                    }
                }
            }
        }
        .navigationTitle("诊断")
        .navigationBarTitleDisplayMode(.inline)
    }
}
