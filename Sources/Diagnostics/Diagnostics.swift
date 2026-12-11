import Foundation

/// 一条诊断日志。
struct DiagnosticEntry: Identifiable {
    let id = UUID()
    let time: Date
    let message: String
}

/// 诊断日志：记录检测、打开 App、备份恢复等关键事件与失败原因，
/// 在诊断页如实展示。不记录任何账号或隐私数据。
@MainActor
final class DiagnosticsLog: ObservableObject {
    @Published private(set) var entries: [DiagnosticEntry] = []

    private let maxEntries = 200

    func log(_ message: String) {
        entries.insert(DiagnosticEntry(time: Date(), message: message), at: 0)
        if entries.count > maxEntries {
            entries.removeLast(entries.count - maxEntries)
        }
    }

    func clear() {
        entries.removeAll()
    }
}
