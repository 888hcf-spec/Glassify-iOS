import Foundation

/// 全局状态：配置存储、诊断日志、目标 App 安装检测结果。
@MainActor
final class AppState: ObservableObject {
    let store = ConfigStore()
    let diagnostics = DiagnosticsLog()

    /// adapterID -> 是否检测到已安装（URL Scheme 检测结果）。
    @Published private(set) var installed: [String: Bool] = [:]
    /// 最近一次检测时间；nil 表示还没检测过。
    @Published private(set) var lastDetection: Date?

    init() {
        refreshDetection()
    }

    /// 用 URL Scheme 重新检测抖音 / 微信是否安装，结果如实记录，不猜测。
    func refreshDetection() {
        var result: [String: Bool] = [:]
        for adapter in AdapterRegistry.all {
            let found = EnvironmentCheck.isInstalled(schemes: adapter.urlSchemes)
            result[adapter.id] = found
            diagnostics.log("检测\(adapter.name)：\(found ? "已检测到安装" : "未检测到")（schemes: \(adapter.urlSchemes.joined(separator: ", "))）")
        }
        installed = result
        lastDetection = Date()
    }

    func isInstalled(_ adapter: any AppAdapter) -> Bool {
        installed[adapter.id] ?? false
    }

    /// 通过 URL Scheme 打开目标 App；失败时记录到诊断日志。
    func openAdapter(_ adapter: any AppAdapter) {
        let log = diagnostics
        EnvironmentCheck.openApp(urlString: adapter.openURLString) { success in
            if success {
                log.log("已打开\(adapter.name)")
            } else {
                log.log("打开\(adapter.name)失败：系统未接受 URL Scheme 跳转（可能未安装）")
            }
        }
    }
}
