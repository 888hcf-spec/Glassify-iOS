import SwiftUI

// MARK: - GlassEngine：玻璃参数到真实渲染的映射
//
// 参数语义（两条渲染路径保持一致，改动在预览里立刻可见）：
// - enabled=false：普通不透明底色，不带玻璃效果。
// - style：iOS 26+ 用原生 Glass（regular / clear / regular+tint）；
//   iOS 17–25 用系统材质（ultraThinMaterial / thinMaterial / 染色填充）。
// - blur：iOS 26+ 控制玻璃下方的磨砂层浓度；iOS 17–25 控制材质厚度
//   （ultraThin -> thin -> regular -> thick），两者都让背景随参数变糊。
// - opacity：控制玻璃的磨砂填充浓度（越高越遮背景）。
// - highlight：控制顶部镜面高光渐变的强度。
// - refraction：控制边缘亮线与投影的强度（模拟边缘折射的亮边）。
// - cornerRadius：直接决定玻璃形状的圆角。
//
// 注意：这套渲染只作用于 Glassify 自己的界面与适配预览。
// 普通签名下没有任何 API 能把玻璃效果画到其他 App 的界面上，
// 原因见 docs/FEASIBILITY.md。

struct GlassSurfaceModifier: ViewModifier {
    let config: GlassConfig
    /// 覆盖圆角；nil 时用 config.cornerRadius。
    var cornerRadiusOverride: CGFloat? = nil
    /// true 时用胶囊形状（忽略圆角参数）。
    var capsule: Bool = false

    @Environment(\.colorScheme) private var colorScheme

    private var radius: CGFloat {
        cornerRadiusOverride ?? CGFloat(config.cornerRadius)
    }

    private var shape: AnyShape {
        if capsule {
            return AnyShape(Capsule())
        }
        return AnyShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    /// 磨砂填充颜色：浅色模式偏白、深色模式偏黑。
    private var frostColor: Color {
        colorScheme == .dark ? Color.black : Color.white
    }

    /// opacity 参数映射出的磨砂层浓度。
    private var frostOpacity: Double {
        max(0, config.opacity - 0.15) * 0.6
    }

    /// blur 参数映射出的额外磨砂浓度（iOS 26+ 路径）。
    private var blurFrostOpacity: Double {
        (config.blur / 40.0) * 0.5
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        if !config.enabled {
            content
                .background(Color(.secondarySystemBackground), in: shape)
                .overlay(edgeOverlay)
        } else if #available(iOS 26.0, *) {
            glassBody(content: content)
        } else {
            materialBody(content: content)
        }
    }

    // MARK: iOS 26+ 原生 Liquid Glass

    @available(iOS 26.0, *)
    private var glassStyle: Glass {
        switch config.style {
        case .regular:
            return .regular
        case .clear:
            return .clear
        case .tinted:
            return .regular.tint(Color(red: 0.38, green: 0.45, blue: 1.0).opacity(0.45))
        }
    }

    @available(iOS 26.0, *)
    @ViewBuilder
    private func glassBody(content: Content) -> some View {
        let base = content
            .background {
                shape.fill(frostColor.opacity(frostOpacity + blurFrostOpacity))
            }
        Group {
            if capsule {
                base.glassEffect(glassStyle, in: Capsule())
            } else {
                base.glassEffect(glassStyle, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            }
        }
        .overlay(highlightOverlay)
        .overlay(edgeOverlay)
        .shadow(color: Color.black.opacity(0.10 + config.refraction * 0.12),
                radius: 6 + config.refraction * 10, y: 3)
    }

    // MARK: iOS 17–25 系统材质回退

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
                    if config.style == .tinted {
                        shape.fill(Color(red: 0.38, green: 0.45, blue: 1.0).opacity(0.16))
                    }
                    shape.fill(frostColor.opacity(frostOpacity))
                }
            }
            .overlay(highlightOverlay)
            .overlay(edgeOverlay)
            .shadow(color: Color.black.opacity(0.10 + config.refraction * 0.12),
                    radius: 6 + config.refraction * 10, y: 3)
    }

    // MARK: 高光与边缘折射（两条路径共用）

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
    /// 把一组玻璃参数应用到当前视图（Glassify 自己的渲染层）。
    func glassSurface(_ config: GlassConfig, cornerRadius: CGFloat? = nil, capsule: Bool = false) -> some View {
        modifier(GlassSurfaceModifier(config: config, cornerRadiusOverride: cornerRadius, capsule: capsule))
    }
}

/// 多个玻璃元素成组渲染：iOS 26+ 用原生 GlassEffectContainer，
/// 让相邻玻璃在视觉上互相融合；旧系统直接渲染内容。
struct GlassGroup<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer {
                content
            }
        } else {
            content
        }
    }
}
