import SwiftUI

// MARK: - Glassify Liquid Glass 组件库
//
// 自研可复用组件，全部真实可交互，接受 GlassConfig 参数，参数真实影响渲染。
//
// 渲染路径（两条，语义一致，标注清楚不冒充）：
// - iOS 26+：苹果官方 Liquid Glass API —— glassEffect(_:in:)、
//   GlassEffectContainer、glassEffectID、glassEffectTransition、
//   Glass.interactive()。目标环境 iPhone 13 / iOS 27.0.1 走这条。
// - iOS 17–25：回退路径，用系统 material + 高光 + 边缘描边保持同样的
//   布局与交互。回退不是官方 Liquid Glass，README 兼容性表有标注。
//
// 边界：这些组件只在 Glassify 自己的界面里渲染。普通签名下目标 App
// （抖音 / 微信）不会加载外部 UI 组件，组件库不声称能注入原 App；
// 三种能力（访问文件 / 应用外部配置 / 加载自研 UI）的区分见
// docs/WCLAB-RESEARCH.md 与适配中心。

// MARK: - 设计 token（圆角 / 间距 / 动画 / 色彩集中定义，组件共用）

enum GlassifyTokens {
    /// 面板默认圆角；实际圆角由 GlassConfig.cornerRadius 决定，token 是上下限参考。
    static let panelCorner: CGFloat = 24
    /// 导航栏 / 工具栏容器圆角下限。
    static let barCorner: CGFloat = 22
    /// 可点控件最小高度（符合 iOS 触控规范）。
    static let controlHeight: CGFloat = 44
    /// 悬浮控件直径。
    static let floatingSize: CGFloat = 56

    static let spacingS: CGFloat = 8
    static let spacingM: CGFloat = 12
    static let spacingL: CGFloat = 16

    /// 品牌染色（蓝紫），tinted 材质与 prominent 按钮共用。
    static let tint = Color(red: 0.38, green: 0.45, blue: 1.0)

    /// 组件状态变化的统一动画曲线。
    static let spring = Animation.spring(response: 0.35, dampingFraction: 0.82)
    /// 选中态滑动等短促反馈的动画曲线。
    static let snappy = Animation.spring(response: 0.30, dampingFraction: 0.88)
}

// MARK: - 组件表面（官方玻璃 / 回退材质的统一入口）

/// 组件表面的形状种类。
enum GlassComponentShape {
    case capsule
    case circle
    case rounded(CGFloat)
}

/// 把 GlassConfig 映射到组件表面渲染。
/// 与 GlassSurfaceModifier 参数语义一致，额外支持 interactive 按压反馈
/// 与 prominent 强调染色，供按钮、工具栏等可交互组件使用。
struct GlassComponentSurface: ViewModifier {
    let config: GlassConfig
    var shapeKind: GlassComponentShape = .capsule
    /// true 时 iOS 26+ 用 Glass.interactive()，按压时玻璃有真实形变反馈。
    var interactive: Bool = false
    /// true 时用品牌色强染色（主要按钮）。
    var prominent: Bool = false

    @Environment(\.colorScheme) private var colorScheme

    private var shape: AnyShape {
        switch shapeKind {
        case .capsule:
            return AnyShape(Capsule())
        case .circle:
            return AnyShape(Circle())
        case .rounded(let radius):
            return AnyShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        }
    }

    private var frostColor: Color {
        colorScheme == .dark ? Color.black : Color.white
    }

    private var frostOpacity: Double {
        max(0, config.opacity - 0.15) * 0.6
    }

    private var blurFrostOpacity: Double {
        (config.blur / 40.0) * 0.5
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        if !config.enabled {
            content
                .background(prominent ? GlassifyTokens.tint : Color(.secondarySystemBackground), in: shape)
                .overlay(edgeOverlay)
        } else if #available(iOS 26.0, *) {
            glassBody(content: content)
        } else {
            materialBody(content: content)
        }
    }

    // MARK: iOS 26+ 官方 Liquid Glass

    @available(iOS 26.0, *)
    private var glassStyle: Glass {
        let base: Glass
        if prominent {
            base = .regular.tint(GlassifyTokens.tint.opacity(0.85))
        } else {
            switch config.style {
            case .regular:
                base = .regular
            case .clear:
                base = .clear
            case .tinted:
                base = .regular.tint(GlassifyTokens.tint.opacity(0.45))
            }
        }
        return interactive ? base.interactive() : base
    }

    @available(iOS 26.0, *)
    @ViewBuilder
    private func glassBody(content: Content) -> some View {
        let base = content
            .background {
                shape.fill(frostColor.opacity(frostOpacity + blurFrostOpacity))
            }
        Group {
            switch shapeKind {
            case .capsule:
                base.glassEffect(glassStyle, in: Capsule())
            case .circle:
                base.glassEffect(glassStyle, in: Circle())
            case .rounded(let radius):
                base.glassEffect(glassStyle, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            }
        }
        .overlay(highlightOverlay)
        .overlay(edgeOverlay)
        .shadow(color: Color.black.opacity(0.10 + config.refraction * 0.12),
                radius: 6 + config.refraction * 10, y: 3)
    }

    // MARK: iOS 17–25 回退（系统材质，不是官方 Liquid Glass）

    private var fallbackMaterial: Material {
        switch config.style {
        case .clear:
            return .ultraThinMaterial
        case .regular, .tinted:
            if config.blur < 10 { return .ultraThinMaterial }
            if config.blur < 20 { return .thinMaterial }
            if config.blur < 30 { return .regularMaterial }
            return .thickMaterial
        }
    }

    @ViewBuilder
    private func materialBody(content: Content) -> some View {
        content
            .background {
                ZStack {
                    shape.fill(fallbackMaterial)
                    if prominent {
                        shape.fill(GlassifyTokens.tint.opacity(0.75))
                    } else if config.style == .tinted {
                        shape.fill(GlassifyTokens.tint.opacity(0.16))
                    }
                    shape.fill(frostColor.opacity(frostOpacity))
                }
            }
            .overlay(highlightOverlay)
            .overlay(edgeOverlay)
            .shadow(color: Color.black.opacity(0.10 + config.refraction * 0.12),
                    radius: 6 + config.refraction * 10, y: 3)
    }

    // MARK: 高光与边缘（两条路径共用，强度由 config 决定）

    private var highlightOverlay: some View {
        shape
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(config.highlight * 0.38),
                        Color.white.opacity(config.highlight * 0.08),
                        Color.white.opacity(0)
                    ],
                    startPoint: .top,
                    endPoint: .center
                )
            )
            .allowsHitTesting(false)
    }

    private var edgeOverlay: some View {
        shape
            .stroke(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.25 + config.refraction * 0.55),
                        Color.white.opacity(config.refraction * 0.18),
                        Color.white.opacity(0.08 + config.refraction * 0.30)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 0.5 + config.refraction * 1.5
            )
            .allowsHitTesting(false)
    }
}

extension View {
    /// 把组件表面应用到当前视图（Glassify 自己的渲染层）。
    func glassComponentSurface(_ config: GlassConfig,
                               shape: GlassComponentShape = .capsule,
                               interactive: Bool = false,
                               prominent: Bool = false) -> some View {
        modifier(GlassComponentSurface(config: config,
                                      shapeKind: shape,
                                      interactive: interactive,
                                      prominent: prominent))
    }
}

// MARK: - GlassifyGlassButton

/// 玻璃按钮。iOS 26+ 用 Glass.interactive() 获得官方按压形变反馈，
/// 回退路径用缩放反馈。prominent 为品牌色强调款。
struct GlassifyGlassButton: View {
    var title: String
    var systemImage: String? = nil
    var config: GlassConfig
    var prominent: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: GlassifyTokens.spacingS) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.semibold))
                }
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(prominent ? Color.white : Color.primary)
            .padding(.horizontal, 18)
            .frame(minHeight: GlassifyTokens.controlHeight)
        }
        .buttonStyle(GlassifyGlassButtonStyle(config: config, prominent: prominent))
    }
}

/// 按钮样式：负责玻璃表面与按压反馈（回退路径的缩放也在这里）。
struct GlassifyGlassButtonStyle: ButtonStyle {
    var config: GlassConfig
    var prominent: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .glassComponentSurface(config, shape: .capsule, interactive: true, prominent: prominent)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(GlassifyTokens.snappy, value: configuration.isPressed)
    }
}

// MARK: - GlassifyGlassPanel

/// 玻璃面板容器，可带标题。圆角由 config.cornerRadius 决定。
struct GlassifyGlassPanel<Content: View>: View {
    var config: GlassConfig
    var title: String? = nil
    let content: Content

    init(config: GlassConfig, title: String? = nil, @ViewBuilder content: () -> Content) {
        self.config = config
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: GlassifyTokens.spacingM) {
            if let title {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(GlassifyTokens.spacingL)
        .glassComponentSurface(config, shape: .rounded(CGFloat(config.cornerRadius)))
    }
}

// MARK: - GlassifyGlassSearchBar

/// 玻璃搜索框：真实 TextField 输入，带清除按钮，文本绑定由调用方持有，
/// 过滤逻辑在调用方真实执行。
struct GlassifyGlassSearchBar: View {
    @Binding var text: String
    var prompt: String = "搜索"
    var config: GlassConfig

    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: GlassifyTokens.spacingS) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            TextField(prompt, text: $text)
                .font(.subheadline)
                .focused($focused)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("清除搜索")
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: GlassifyTokens.controlHeight)
        .glassComponentSurface(config, shape: .capsule, interactive: true)
        .onTapGesture {
            focused = true
        }
    }
}

// MARK: - GlassifyGlassToolbar

/// 工具栏的一项：图标、标题与真实动作。
struct GlassifyGlassToolbarItem: Identifiable {
    let id: String
    let title: String
    let systemImage: String
    let action: () -> Void
}

/// 玻璃工具栏：多个图标按钮成组放在一个玻璃胶囊里。
/// iOS 26+ 用 GlassEffectContainer 让整组玻璃融合渲染，
/// 每个按钮自身是 interactive 玻璃。
struct GlassifyGlassToolbar: View {
    var items: [GlassifyGlassToolbarItem]
    var config: GlassConfig

    var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: GlassifyTokens.spacingS) {
                toolbarRow
            }
        } else {
            toolbarRow
        }
    }

    private var toolbarRow: some View {
        HStack(spacing: GlassifyTokens.spacingS) {
            ForEach(items) { item in
                Button(action: item.action) {
                    VStack(spacing: 2) {
                        Image(systemName: item.systemImage)
                            .font(.system(size: 17, weight: .semibold))
                        Text(item.title)
                            .font(.caption2)
                    }
                    .foregroundStyle(.primary)
                    .frame(minWidth: 56, minHeight: GlassifyTokens.controlHeight)
                    .padding(.vertical, 4)
                }
                .buttonStyle(GlassifyGlassButtonStyle(config: config))
            }
        }
        .padding(6)
        .glassComponentSurface(config, shape: .capsule)
    }
}
