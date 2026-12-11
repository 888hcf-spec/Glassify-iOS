import SwiftUI

// MARK: - 玻璃材质风格

/// Glassify 预览渲染层支持的三种玻璃材质。
/// iOS 26+ 映射到原生 Liquid Glass（Glass.regular / Glass.clear / 带 tint 的 regular），
/// iOS 17–25 映射到系统材质（ultraThinMaterial 等）加高光与边缘描边。
enum GlassMaterialStyle: String, Codable, CaseIterable, Identifiable {
    case regular
    case clear
    case tinted

    var id: String { rawValue }

    var title: String {
        switch self {
        case .regular: return "常规"
        case .clear: return "清透"
        case .tinted: return "染色"
        }
    }

    var note: String {
        switch self {
        case .regular: return "标准液态玻璃，磨砂感适中"
        case .clear: return "更透明，背景透出更多"
        case .tinted: return "带蓝紫色调的玻璃"
        }
    }
}

// MARK: - 玻璃参数（每个目标 App 一份独立配置）

/// 一组液态玻璃参数。参数真实作用于 Glassify 内的适配预览渲染层；
/// 普通签名下无法把这些参数应用到抖音 / 微信本身（原因见 docs/FEASIBILITY.md）。
struct GlassConfig: Codable, Equatable {
    /// 效果总开关。关闭后预览界面恢复为普通不透明底色。
    var enabled: Bool = true
    /// 玻璃不透明度 0.15...1，越高越磨砂、越遮背景。
    var opacity: Double = 0.55
    /// 背景模糊程度 0...40，越高背景越糊。
    var blur: Double = 18
    /// 高光强度 0...1，控制顶部镜面高光。
    var highlight: Double = 0.6
    /// 边缘折射 0...1，控制边缘亮线与投影的强度。
    var refraction: Double = 0.5
    /// 圆角半径 0...40。
    var cornerRadius: Double = 24
    /// 材质风格。
    var style: GlassMaterialStyle = .regular

    static let standard = GlassConfig()
}

// MARK: - 适配界面

/// 预览界面的种类，决定 SurfacePreviews 用哪种布局建模渲染。
enum SurfaceKind: String, Codable {
    case tabBar        // 底部导航栏
    case topBar        // 顶部导航区域
    case commentPanel  // 评论面板
    case profile       // 个人主页
    case search        // 搜索页面
    case popupMenu     // 弹出菜单
    case chatToolbar   // 聊天工具栏
    case profileCard   // 个人资料页
    case settingsList  // 设置页面
}

/// 目标 App 的一个界面（在 Glassify 内建模预览，不读取原 App 数据）。
struct AdapterSurface: Identifiable, Equatable {
    let id: String
    let title: String
    let symbol: String
    let note: String
    let kind: SurfaceKind
}
