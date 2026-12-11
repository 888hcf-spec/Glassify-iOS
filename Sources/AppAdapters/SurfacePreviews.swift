import SwiftUI

// MARK: - 适配预览渲染层
//
// 这里按抖音 / 微信的公开界面结构建模，在 Glassify 内部渲染液态玻璃效果。
// 预览不读取目标 App 的任何数据，也不会改变目标 App 本身的外观；
// 普通签名下没有 API 能做到后者（见 docs/FEASIBILITY.md）。
// 图标全部使用 SF Symbols，不使用抖音 / 微信的商标图形。

/// 预览用的彩色背景，让玻璃的透光与模糊效果可见。
struct PreviewBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.13, green: 0.20, blue: 0.55),
                    Color(red: 0.35, green: 0.25, blue: 0.75),
                    Color(red: 0.75, green: 0.30, blue: 0.55)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color.cyan.opacity(0.55))
                .frame(width: 190, height: 190)
                .blur(radius: 42)
                .offset(x: -110, y: -150)
            Circle()
                .fill(Color.orange.opacity(0.50))
                .frame(width: 170, height: 170)
                .blur(radius: 46)
                .offset(x: 120, y: 60)
            Circle()
                .fill(Color.green.opacity(0.40))
                .frame(width: 150, height: 150)
                .blur(radius: 44)
                .offset(x: -90, y: 190)
        }
    }
}

/// 单个界面的预览（带“Glassify 内预览”标注）。
struct SurfacePreviewView: View {
    let adapter: any AppAdapter
    let surface: AdapterSurface
    let config: GlassConfig

    var body: some View {
        ZStack {
            PreviewBackdrop()
            SurfaceContent(adapter: adapter, surface: surface, config: config)
                .padding(18)
            VStack {
                HStack {
                    Text("Glassify 内预览，不改变原 App")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .glassSurface(config, capsule: true)
                    Spacer()
                }
                Spacer()
            }
            .padding(12)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

/// 效果设置页的代表性预览：顶部栏 + 底部栏同屏，随参数实时变化。
struct RepresentativePreview: View {
    let adapter: any AppAdapter
    let config: GlassConfig

    var body: some View {
        ZStack {
            PreviewBackdrop()
            VStack(spacing: 0) {
                TopBarPreview(adapter: adapter, config: config)
                Spacer()
                VStack(spacing: 6) {
                    Image(systemName: adapter.badgeSymbol)
                        .font(.system(size: 34))
                        .foregroundStyle(.white.opacity(0.9))
                    Text("\(adapter.name)界面预览")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("参数作用于 Glassify 内的预览渲染层")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                TabBarPreview(adapter: adapter, config: config)
            }
            .padding(14)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

// MARK: - 按界面种类分发

struct SurfaceContent: View {
    let adapter: any AppAdapter
    let surface: AdapterSurface
    let config: GlassConfig

    var body: some View {
        switch surface.kind {
        case .tabBar:
            VStack {
                Spacer()
                TabBarPreview(adapter: adapter, config: config)
            }
        case .topBar:
            VStack {
                TopBarPreview(adapter: adapter, config: config)
                Spacer()
            }
        case .commentPanel:
            VStack {
                Spacer()
                CommentPanelPreview(config: config)
            }
        case .profile:
            ProfilePreview(config: config)
        case .search:
            SearchPreview(config: config)
        case .popupMenu:
            PopupMenuPreview(adapter: adapter, config: config)
        case .chatToolbar:
            ChatToolbarPreview(config: config)
        case .profileCard:
            ProfileCardPreview(config: config)
        case .settingsList:
            SettingsListPreview(config: config)
        }
    }
}

// MARK: - 共用小组件

private struct PreviewTabItem: View {
    let symbol: String
    let title: String
    var selected: Bool = false

    var body: some View {
        VStack(spacing: 3) {
            Image(systemName: symbol)
                .font(.system(size: 20))
            Text(title)
                .font(.caption2)
        }
        .foregroundStyle(selected ? Color.white : Color.white.opacity(0.72))
        .frame(maxWidth: .infinity)
    }
}

private struct PreviewAvatar: View {
    var size: CGFloat = 40
    var symbol: String = "person.fill"

    var body: some View {
        Circle()
            .fill(LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.42))
                    .foregroundStyle(.white)
            }
    }
}

private struct PreviewRow: View {
    let symbol: String
    let title: String
    var detail: String? = nil
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 17))
                .foregroundStyle(.white)
                .frame(width: 26)
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.white)
            Spacer()
            if let detail {
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(.vertical, 11)
        .padding(.horizontal, 14)
    }
}

// MARK: - 底部导航栏

struct TabBarPreview: View {
    let adapter: any AppAdapter
    let config: GlassConfig

    var body: some View {
        GlassGroup {
            HStack(spacing: 0) {
                if adapter.id == "douyin" {
                    PreviewTabItem(symbol: "house.fill", title: "首页", selected: true)
                    PreviewTabItem(symbol: "person.2.fill", title: "朋友")
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.white)
                            .frame(width: 44, height: 30)
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.black)
                    }
                    .frame(maxWidth: .infinity)
                    PreviewTabItem(symbol: "message.fill", title: "消息")
                    PreviewTabItem(symbol: "person.fill", title: "我")
                } else {
                    PreviewTabItem(symbol: "message.fill", title: "微信", selected: true)
                    PreviewTabItem(symbol: "person.2.fill", title: "通讯录")
                    PreviewTabItem(symbol: "safari.fill", title: "发现")
                    PreviewTabItem(symbol: "person.fill", title: "我")
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 8)
            .glassSurface(config)
        }
    }
}

// MARK: - 顶部导航区域

struct TopBarPreview: View {
    let adapter: any AppAdapter
    let config: GlassConfig

    var body: some View {
        GlassGroup {
            if adapter.id == "douyin" {
                HStack(spacing: 18) {
                    Image(systemName: "play.tv.fill")
                        .font(.system(size: 19))
                    Text("关注")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.75))
                    VStack(spacing: 3) {
                        Text("推荐")
                            .font(.headline)
                        Capsule()
                            .fill(Color.white)
                            .frame(width: 26, height: 3)
                    }
                    Spacer()
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 19, weight: .semibold))
                        .frame(width: 38, height: 38)
                        .glassSurface(config, capsule: true)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .glassSurface(config)
            } else {
                HStack(spacing: 12) {
                    Text("微信")
                        .font(.headline)
                    Spacer()
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .glassSurface(config, capsule: true)
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .glassSurface(config, capsule: true)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .glassSurface(config)
            }
        }
    }
}

// MARK: - 评论面板（抖音）

struct CommentPanelPreview: View {
    let config: GlassConfig

    private let comments: [(String, String, String)] = [
        ("示例用户甲", "这个玻璃质感确实好看", "1.2万"),
        ("示例用户乙", "导航栏要是能这样就好了", "8432"),
        ("示例用户丙", "参数可以自己调吗", "5210")
    ]

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.white.opacity(0.55))
                .frame(width: 42, height: 5)
                .padding(.top, 10)
            HStack {
                Text("全部评论")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            ForEach(comments, id: \.0) { comment in
                HStack(alignment: .top, spacing: 10) {
                    PreviewAvatar(size: 34)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(comment.0)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.75))
                        Text(comment.1)
                            .font(.subheadline)
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    VStack(spacing: 2) {
                        Image(systemName: "heart")
                            .font(.system(size: 15))
                        Text(comment.2)
                            .font(.caption2)
                    }
                    .foregroundStyle(.white.opacity(0.8))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }

            HStack(spacing: 10) {
                Text("留下你的精彩评论吧")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .glassSurface(config, capsule: true)
                Image(systemName: "face.smiling")
                    .font(.system(size: 22))
                    .foregroundStyle(.white)
            }
            .padding(14)
        }
        .glassSurface(config)
    }
}

// MARK: - 个人主页（抖音）

struct ProfilePreview: View {
    let config: GlassConfig

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                PreviewAvatar(size: 64)
                VStack(alignment: .leading, spacing: 5) {
                    Text("示例昵称")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Text("抖音号：示例账号")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
            }
            .padding(16)
            .glassSurface(config)

            HStack(spacing: 0) {
                statItem(value: "128", title: "关注")
                statItem(value: "56.8万", title: "粉丝")
                statItem(value: "302万", title: "获赞")
            }
            .padding(.vertical, 14)
            .glassSurface(config)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                ForEach(0..<6, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.22))
                        .aspectRatio(0.78, contentMode: .fit)
                        .overlay {
                            Image(systemName: "play.fill")
                                .foregroundStyle(.white.opacity(0.85))
                        }
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func statItem(value: String, title: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.headline)
                .foregroundStyle(.white)
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 搜索页面（抖音）

struct SearchPreview: View {
    let config: GlassConfig

    private let hotWords = ["液态玻璃", "iOS 26 新功能", "手机摄影技巧", "今日热点", "同城美食"]

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                    Text("搜索你感兴趣的内容")
                        .font(.subheadline)
                    Spacer()
                }
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .glassSurface(config, capsule: true)
                Text("取消")
                    .font(.subheadline)
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 0) {
                Text("热门搜索")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.top, 14)
                    .padding(.bottom, 6)
                ForEach(Array(hotWords.enumerated()), id: \.offset) { index, word in
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(index < 3 ? Color.orange : Color.white.opacity(0.7))
                            .frame(width: 20)
                        Text(word)
                            .font(.subheadline)
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                }
                .padding(.bottom, 8)
            }
            .glassSurface(config)
            Spacer(minLength: 0)
        }
    }
}

// MARK: - 弹出菜单

struct PopupMenuPreview: View {
    let adapter: any AppAdapter
    let config: GlassConfig

    private var items: [(String, String)] {
        if adapter.id == "douyin" {
            return [
                ("square.and.arrow.up", "分享"),
                ("star", "收藏"),
                ("eye.slash", "不感兴趣"),
                ("exclamationmark.bubble", "举报")
            ]
        }
        return [
            ("person.2", "发起群聊"),
            ("person.badge.plus", "添加朋友"),
            ("qrcode.viewfinder", "扫一扫"),
            ("creditcard", "收付款")
        ]
    }

    var body: some View {
        VStack {
            HStack {
                Spacer()
                VStack(spacing: 0) {
                    ForEach(items, id: \.1) { item in
                        PreviewRow(symbol: item.0, title: item.1, chevron: false)
                        if item.1 != items.last?.1 {
                            Divider()
                                .overlay(Color.white.opacity(0.25))
                                .padding(.leading, 52)
                        }
                    }
                }
                .frame(width: 218)
                .glassSurface(config)
            }
            Spacer()
        }
    }
}

// MARK: - 聊天工具栏（微信）

struct ChatToolbarPreview: View {
    let config: GlassConfig

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                bubble(text: "在吗？看看这个玻璃效果", mine: false)
                Spacer(minLength: 60)
            }
            HStack {
                Spacer(minLength: 60)
                bubble(text: "好看，导航栏也是玻璃的", mine: true)
            }
            Spacer()
            HStack(spacing: 10) {
                Image(systemName: "mic.circle")
                    .font(.system(size: 30))
                    .foregroundStyle(.white)
                Text("发送消息（示例）")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .glassSurface(config, capsule: true)
                Image(systemName: "face.smiling")
                    .font(.system(size: 27))
                    .foregroundStyle(.white)
                Image(systemName: "plus.circle")
                    .font(.system(size: 30))
                    .foregroundStyle(.white)
            }
            .padding(12)
            .glassSurface(config)
        }
    }

    private func bubble(text: String, mine: Bool) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .glassSurface(config, cornerRadius: 16)
    }
}

// MARK: - 个人资料页（微信）

struct ProfileCardPreview: View {
    let config: GlassConfig

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                PreviewAvatar(size: 62, symbol: "person.fill")
                VStack(alignment: .leading, spacing: 5) {
                    Text("示例昵称")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Text("微信号：wxid_示例")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Image(systemName: "qrcode")
                    .font(.system(size: 20))
                    .foregroundStyle(.white.opacity(0.85))
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(16)
            .glassSurface(config)

            VStack(spacing: 0) {
                PreviewRow(symbol: "creditcard", title: "服务")
                Divider().overlay(Color.white.opacity(0.25)).padding(.leading, 52)
                PreviewRow(symbol: "star", title: "收藏")
                Divider().overlay(Color.white.opacity(0.25)).padding(.leading, 52)
                PreviewRow(symbol: "photo.on.rectangle", title: "朋友圈")
                Divider().overlay(Color.white.opacity(0.25)).padding(.leading, 52)
                PreviewRow(symbol: "gearshape", title: "设置")
            }
            .padding(.vertical, 6)
            .glassSurface(config)
            Spacer(minLength: 0)
        }
    }
}

// MARK: - 设置页面（微信）

struct SettingsListPreview: View {
    let config: GlassConfig

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                Spacer()
                Text("设置")
                    .font(.headline)
                Spacer()
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .opacity(0)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .glassSurface(config)

            VStack(spacing: 0) {
                PreviewRow(symbol: "person.crop.circle", title: "账号与安全")
                Divider().overlay(Color.white.opacity(0.25)).padding(.leading, 52)
                PreviewRow(symbol: "bell", title: "新消息通知")
                Divider().overlay(Color.white.opacity(0.25)).padding(.leading, 52)
                PreviewRow(symbol: "lock.shield", title: "隐私")
                Divider().overlay(Color.white.opacity(0.25)).padding(.leading, 52)
                PreviewRow(symbol: "gearshape.2", title: "通用")
            }
            .padding(.vertical, 6)
            .glassSurface(config)

            VStack(spacing: 0) {
                PreviewRow(symbol: "questionmark.circle", title: "帮助与反馈")
                Divider().overlay(Color.white.opacity(0.25)).padding(.leading, 52)
                PreviewRow(symbol: "info.circle", title: "关于微信", detail: "示例")
            }
            .padding(.vertical, 6)
            .glassSurface(config)
            Spacer(minLength: 0)
        }
    }
}
