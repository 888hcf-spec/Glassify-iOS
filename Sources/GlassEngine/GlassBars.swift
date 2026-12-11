import SwiftUI

// MARK: - Glassify 组件库（栏与浮层）
//
// NavigationBar / TabBar / Sheet / FloatingControl。
// iOS 26+ 使用官方 Liquid Glass API：GlassEffectContainer 成组渲染、
// glassEffectID + glassEffectTransition(.matchedGeometry) 做选中透镜滑动
// 与悬浮控件展开变形、Glass.interactive() 按压反馈。
// iOS 17–25 回退到系统材质 + matchedGeometryEffect，布局与交互一致，
// 但回退不是官方 Liquid Glass（README 兼容性表有标注）。
// 组件只在 Glassify 界面内渲染，不注入目标 App（见 docs/WCLAB-RESEARCH.md）。

// MARK: - GlassifyGlassNavigationBar

/// 玻璃导航栏：居中标题 + 左右可选图标按钮（真实动作由调用方传入）。
struct GlassifyGlassNavigationBar: View {
    var title: String
    var config: GlassConfig
    var leadingSymbol: String? = nil
    var leadingAction: (() -> Void)? = nil
    var trailingSymbol: String? = nil
    var trailingAction: (() -> Void)? = nil

    var body: some View {
        ZStack {
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(1)
            HStack {
                if let leadingSymbol, let leadingAction {
                    iconButton(symbol: leadingSymbol, action: leadingAction)
                }
                Spacer()
                if let trailingSymbol, let trailingAction {
                    iconButton(symbol: trailingSymbol, action: trailingAction)
                }
            }
        }
        .padding(.horizontal, GlassifyTokens.spacingM)
        .frame(minHeight: 54)
        .glassComponentSurface(config, shape: .rounded(max(GlassifyTokens.barCorner, CGFloat(config.cornerRadius))))
    }

    private func iconButton(symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 38, height: 38)
        }
        .buttonStyle(GlassifyGlassCircleButtonStyle(config: config))
    }
}

/// 圆形玻璃图标按钮样式（导航栏、悬浮控件共用）。
struct GlassifyGlassCircleButtonStyle: ButtonStyle {
    var config: GlassConfig
    var prominent: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .glassComponentSurface(config, shape: .circle, interactive: true, prominent: prominent)
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(GlassifyTokens.snappy, value: configuration.isPressed)
    }
}

// MARK: - GlassifyGlassTabBar

/// TabBar 的一项。
struct GlassifyGlassTabItem: Identifiable {
    let id: String
    let title: String
    let systemImage: String
}

/// 玻璃 TabBar：选中态是一块玻璃透镜，切换时滑动变形到新位置。
/// iOS 26+：GlassEffectContainer + glassEffectID + matchedGeometry 过渡；
/// 回退：材质胶囊 + matchedGeometryEffect。选择绑定由调用方持有，
/// 切换真实改变调用方内容。
struct GlassifyGlassTabBar: View {
    var items: [GlassifyGlassTabItem]
    @Binding var selection: String
    var config: GlassConfig

    @Namespace private var lensNamespace

    var body: some View {
        Group {
            if #available(iOS 26.0, *), config.enabled {
                GlassEffectContainer(spacing: 4) {
                    tabRow
                }
            } else {
                tabRow
            }
        }
        .padding(5)
        .glassComponentSurface(config, shape: .capsule)
        .animation(GlassifyTokens.snappy, value: selection)
    }

    private var tabRow: some View {
        HStack(spacing: 4) {
            ForEach(items) { item in
                tabButton(item)
            }
        }
    }

    private func tabButton(_ item: GlassifyGlassTabItem) -> some View {
        let isSelected = selection == item.id
        return Button {
            withAnimation(GlassifyTokens.snappy) {
                selection = item.id
            }
        } label: {
            VStack(spacing: 2) {
                Image(systemName: item.systemImage)
                    .font(.system(size: 18, weight: .semibold))
                Text(item.title)
                    .font(.caption2.weight(isSelected ? .semibold : .regular))
            }
            .foregroundStyle(isSelected ? Color.primary : Color.secondary)
            .frame(maxWidth: .infinity, minHeight: GlassifyTokens.controlHeight)
            .padding(.vertical, 3)
            .background {
                if isSelected {
                    lens
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// 选中透镜本体。两条渲染路径共用同一个标识，切换时变形滑动。
    @ViewBuilder
    private var lens: some View {
        if #available(iOS 26.0, *), config.enabled {
            Color.clear
                .glassEffect(lensGlass, in: Capsule())
                .glassEffectID("glassifyTabLens", in: lensNamespace)
                .glassEffectTransition(.matchedGeometry)
        } else {
            Capsule()
                .fill(config.enabled ? AnyShapeStyle(.thinMaterial) : AnyShapeStyle(Color(.tertiarySystemBackground)))
                .overlay {
                    Capsule()
                        .stroke(Color.white.opacity(0.25 + config.refraction * 0.4),
                                lineWidth: 0.5 + config.refraction)
                }
                .matchedGeometryEffect(id: "glassifyTabLens", in: lensNamespace)
        }
    }

    @available(iOS 26.0, *)
    private var lensGlass: Glass {
        switch config.style {
        case .regular:
            return .regular.interactive()
        case .clear:
            return .clear.interactive()
        case .tinted:
            return .regular.tint(GlassifyTokens.tint.opacity(0.45)).interactive()
        }
    }
}

// MARK: - GlassifyGlassSheet

/// 玻璃底部面板：遮罩 + 浮动玻璃面板，点遮罩、点关闭或下滑均可收起。
/// 内容是调用方的真实设置项，不是摆设。用 glassifyGlassSheet 修饰器挂载。
struct GlassifyGlassSheetModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    var title: String
    var config: GlassConfig
    let sheetContent: SheetContent

    @State private var dragOffset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented {
                    ZStack(alignment: .bottom) {
                        Color.black.opacity(0.35)
                            .ignoresSafeArea()
                            .onTapGesture { dismiss() }
                        panel
                            .offset(y: dragOffset)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .animation(GlassifyTokens.spring, value: isPresented)
    }

    private var panel: some View {
        VStack(alignment: .leading, spacing: GlassifyTokens.spacingM) {
            Capsule()
                .fill(Color.secondary.opacity(0.45))
                .frame(width: 40, height: 5)
                .frame(maxWidth: .infinity)
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.primary)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(GlassifyGlassCircleButtonStyle(config: config))
                .accessibilityLabel("关闭")
            }
            sheetContent
        }
        .padding(GlassifyTokens.spacingL)
        .glassComponentSurface(config, shape: .rounded(CGFloat(config.cornerRadius) + 6))
        .padding(.horizontal, GlassifyTokens.spacingM)
        .padding(.bottom, GlassifyTokens.spacingM)
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = max(0, value.translation.height)
                }
                .onEnded { value in
                    if value.translation.height > 90 {
                        dismiss()
                    } else {
                        withAnimation(GlassifyTokens.spring) {
                            dragOffset = 0
                        }
                    }
                }
        )
    }

    private func dismiss() {
        withAnimation(GlassifyTokens.spring) {
            isPresented = false
        }
        dragOffset = 0
    }
}

extension View {
    /// 挂载 Glassify 玻璃底部面板。
    func glassifyGlassSheet<SheetContent: View>(isPresented: Binding<Bool>,
                                                title: String,
                                                config: GlassConfig,
                                                @ViewBuilder content: () -> SheetContent) -> some View {
        modifier(GlassifyGlassSheetModifier(isPresented: isPresented,
                                            title: title,
                                            config: config,
                                            sheetContent: content()))
    }
}

// MARK: - GlassifyGlassFloatingControl

/// 悬浮控件的一项：图标、标题与真实动作。
struct GlassifyGlassFloatingItem: Identifiable {
    let id: String
    let title: String
    let systemImage: String
    let action: () -> Void
}

/// 玻璃悬浮控件：收起时是圆形玻璃按钮，展开时变形为动作面板。
/// iOS 26+：同一 glassEffectID + matchedGeometry 过渡实现官方变形；
/// 回退：matchedGeometryEffect。点任意一项执行真实动作并收起。
/// 调用方用 overlay 放在右下角。
struct GlassifyGlassFloatingControl: View {
    var items: [GlassifyGlassFloatingItem]
    var config: GlassConfig

    @State private var expanded = false
    @Namespace private var morphNamespace

    var body: some View {
        Group {
            if #available(iOS 26.0, *), config.enabled {
                GlassEffectContainer(spacing: GlassifyTokens.spacingM) {
                    morphContent
                }
            } else {
                morphContent
            }
        }
        .animation(GlassifyTokens.spring, value: expanded)
    }

    @ViewBuilder
    private var morphContent: some View {
        if expanded {
            expandedPanel
        } else {
            collapsedButton
        }
    }

    private var collapsedButton: some View {
        Button {
            withAnimation(GlassifyTokens.spring) {
                expanded = true
            }
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: GlassifyTokens.floatingSize, height: GlassifyTokens.floatingSize)
        }
        .buttonStyle(.plain)
        .modifier(FloatingMorphSurface(config: config,
                                       shapeKind: .circle,
                                       prominent: true,
                                       namespace: morphNamespace))
        .accessibilityLabel("展开快捷动作")
    }

    private var expandedPanel: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(items) { item in
                Button {
                    withAnimation(GlassifyTokens.spring) {
                        expanded = false
                    }
                    item.action()
                } label: {
                    HStack(spacing: GlassifyTokens.spacingM) {
                        Image(systemName: item.systemImage)
                            .font(.system(size: 16, weight: .semibold))
                            .frame(width: 24)
                        Text(item.title)
                            .font(.subheadline.weight(.medium))
                        Spacer(minLength: 24)
                    }
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 14)
                    .frame(minHeight: GlassifyTokens.controlHeight)
                    .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            Divider()
                .padding(.horizontal, 14)
            Button {
                withAnimation(GlassifyTokens.spring) {
                    expanded = false
                }
            } label: {
                HStack(spacing: GlassifyTokens.spacingM) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 24)
                    Text("收起")
                        .font(.subheadline.weight(.medium))
                    Spacer(minLength: 24)
                }
                .foregroundStyle(.secondary)
                .padding(.horizontal, 14)
                .frame(minHeight: GlassifyTokens.controlHeight)
                .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, GlassifyTokens.spacingS)
        .frame(width: 230)
        .modifier(FloatingMorphSurface(config: config,
                                       shapeKind: .rounded(CGFloat(config.cornerRadius)),
                                       prominent: false,
                                       namespace: morphNamespace))
    }
}

/// 悬浮控件变形表面：收起与展开两态共用同一标识，切换时变形过渡。
/// iOS 26+ 用 glassEffectID + glassEffectTransition(.matchedGeometry)，
/// 回退用 matchedGeometryEffect + 材质表面。
struct FloatingMorphSurface: ViewModifier {
    let config: GlassConfig
    var shapeKind: GlassComponentShape
    var prominent: Bool
    let namespace: Namespace.ID

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *), config.enabled {
            content
                .glassComponentSurface(config, shape: shapeKind, interactive: true, prominent: prominent)
                .glassEffectID("glassifyFloating", in: namespace)
                .glassEffectTransition(.matchedGeometry)
        } else {
            content
                .glassComponentSurface(config, shape: shapeKind, interactive: true, prominent: prominent)
                .matchedGeometryEffect(id: "glassifyFloating", in: namespace)
        }
    }
}
