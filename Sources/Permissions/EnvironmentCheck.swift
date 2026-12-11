import Foundation
import UIKit

/// 当前运行环境与能力的如实报告。
struct EnvironmentReport {
    var iosVersion: String
    var deviceModel: String
    var deviceIdentifier: String
    var glassEffectAvailable: Bool
    var environmentName: String
    var environmentBasis: String
}

/// 环境与能力检测：只使用公开 API，结果如实呈现，不猜测、不伪造。
enum EnvironmentCheck {

    static func report() -> EnvironmentReport {
        let identifier = deviceIdentifier()
        let glassAvailable: Bool
        if #available(iOS 26.0, *) {
            glassAvailable = true
        } else {
            glassAvailable = false
        }
        return EnvironmentReport(
            iosVersion: UIDevice.current.systemVersion,
            deviceModel: friendlyModel(identifier),
            deviceIdentifier: identifier,
            glassEffectAvailable: glassAvailable,
            environmentName: "普通签名环境",
            environmentBasis: "本 App 以普通签名方式运行在自己的沙盒内。iOS 不提供检测 TrollStore 或越狱状态的公开 API，因此不声称排除其他环境；Glassify 只按普通签名的能力提供功能。"
        )
    }

    /// 通过 URL Scheme 检测目标 App 是否安装。
    /// scheme 必须已声明在 Info.plist 的 LSApplicationQueriesSchemes 中。
    @MainActor
    static func isInstalled(schemes: [String]) -> Bool {
        for scheme in schemes {
            if let url = URL(string: scheme + "://"),
               UIApplication.shared.canOpenURL(url) {
                return true
            }
        }
        return false
    }

    /// 通过 URL Scheme 打开目标 App，回调报告系统是否接受跳转。
    @MainActor
    static func openApp(urlString: String, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(false)
            return
        }
        UIApplication.shared.open(url, options: [:]) { success in
            DispatchQueue.main.async {
                completion(success)
            }
        }
    }

    /// 设备型号标识（如 iPhone14,5）。模拟器返回模拟器标识。
    static func deviceIdentifier() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)
        var identifier = ""
        for child in mirror.children {
            if let value = child.value as? Int8, value != 0 {
                identifier.append(Character(UnicodeScalar(UInt8(value))))
            }
        }
        return identifier.isEmpty ? "unknown" : identifier
    }

    /// 常见机型的友好名称；未知标识原样返回，不猜测。
    static func friendlyModel(_ identifier: String) -> String {
        let names: [String: String] = [
            "iPhone13,1": "iPhone 12 mini",
            "iPhone13,2": "iPhone 12",
            "iPhone13,3": "iPhone 12 Pro",
            "iPhone13,4": "iPhone 12 Pro Max",
            "iPhone14,2": "iPhone 13 Pro",
            "iPhone14,3": "iPhone 13 Pro Max",
            "iPhone14,4": "iPhone 13 mini",
            "iPhone14,5": "iPhone 13",
            "iPhone14,6": "iPhone SE（第 3 代）",
            "iPhone14,7": "iPhone 14",
            "iPhone14,8": "iPhone 14 Plus",
            "iPhone15,2": "iPhone 14 Pro",
            "iPhone15,3": "iPhone 14 Pro Max",
            "iPhone15,4": "iPhone 15",
            "iPhone15,5": "iPhone 15 Plus",
            "iPhone16,1": "iPhone 15 Pro",
            "iPhone16,2": "iPhone 15 Pro Max",
            "iPhone17,1": "iPhone 16 Pro",
            "iPhone17,2": "iPhone 16 Pro Max",
            "iPhone17,3": "iPhone 16",
            "iPhone17,4": "iPhone 16 Plus",
            "iPhone17,5": "iPhone 16e",
            "iPhone18,1": "iPhone 17 Pro",
            "iPhone18,2": "iPhone 17 Pro Max",
            "iPhone18,3": "iPhone 17",
            "iPhone18,4": "iPhone Air"
        ]
        if let name = names[identifier] {
            return name
        }
        if identifier == "arm64" || identifier == "x86_64" {
            return "模拟器"
        }
        return identifier
    }
}
