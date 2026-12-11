import SwiftUI

// MARK: - AppAdapter 协议
//
// 每个目标 App 一个 Adapter：声明它的 URL Scheme（用于检测安装与打开）、
// 需要建模预览的界面清单，以及能力说明。新增目标 App 时只要再写一个
// 符合协议的类型并注册到 AdapterRegistry，不需要改其他模块。
//
// 边界：Adapter 不读取目标 App 的任何数据（普通签名下也读不到），
// 预览界面是按目标 App 的公开布局结构在 Glassify 内重新建模渲染的。

protocol AppAdapter {
    /// 唯一标识，同时用作配置存储的键。
    var id: String { get }
    /// 显示名称。
    var name: String { get }
    /// 英文名。
    var englishName: String { get }
    /// 用于检测是否安装的 URL Scheme（必须同时写进 Info.plist 的
    /// LSApplicationQueriesSchemes，否则 canOpenURL 永远返回 false）。
    var urlSchemes: [String] { get }
    /// 打开原 App 用的 URL。
    var openURLString: String { get }
    /// Glassify 自绘徽章用的 SF Symbol（不是原 App 图标）。
    var badgeSymbol: String { get }
    /// 自绘徽章的渐变色。
    var badgeGradient: [Color] { get }
    /// 建模预览的界面清单。
    var surfaces: [AdapterSurface] { get }
    /// 能力说明（一句话，如实描述当前环境能做什么）。
    var capabilityNote: String { get }
}

// MARK: - 抖音适配

struct DouyinAdapter: AppAdapter {
    let id = "douyin"
    let name = "抖音"
    let englishName = "Douyin"
    let urlSchemes = ["douyin", "snssdk1128"]
    let openURLString = "douyin://"
    let badgeSymbol = "play.rectangle.fill"
    let badgeGradient = [Color(red: 0.16, green: 0.20, blue: 0.42),
                         Color(red: 0.10, green: 0.55, blue: 0.72)]
    let capabilityNote = "预览可用；普通签名下无法把玻璃效果注入抖音本身。"

    let surfaces: [AdapterSurface] = [
        AdapterSurface(id: "douyin-tabbar", title: "底部导航栏", symbol: "rectangle.bottomthird.inset.filled",
                       note: "首页 / 朋友 / 发布 / 消息 / 我", kind: .tabBar),
        AdapterSurface(id: "douyin-topbar", title: "顶部导航区域", symbol: "rectangle.topthird.inset.filled",
                       note: "关注 / 推荐切换与搜索入口", kind: .topBar),
        AdapterSurface(id: "douyin-comments", title: "评论面板", symbol: "text.bubble",
                       note: "从底部升起的评论列表与输入栏", kind: .commentPanel),
        AdapterSurface(id: "douyin-profile", title: "个人主页", symbol: "person.crop.rectangle",
                       note: "头像、数据统计与作品网格", kind: .profile),
        AdapterSurface(id: "douyin-search", title: "搜索页面", symbol: "magnifyingglass",
                       note: "搜索框与热门搜索列表", kind: .search),
        AdapterSurface(id: "douyin-menu", title: "弹出菜单", symbol: "ellipsis.circle",
                       note: "分享 / 收藏 / 不感兴趣等操作菜单", kind: .popupMenu)
    ]
}

// MARK: - 微信适配

struct WeChatAdapter: AppAdapter {
    let id = "wechat"
    let name = "微信"
    let englishName = "WeChat"
    let urlSchemes = ["weixin", "wechat"]
    let openURLString = "weixin://"
    let badgeSymbol = "message.fill"
    let badgeGradient = [Color(red: 0.10, green: 0.55, blue: 0.38),
                         Color(red: 0.08, green: 0.42, blue: 0.55)]
    let capabilityNote = "预览可用；普通签名下无法把玻璃效果注入微信本身，且不触碰任何聊天与账号数据。"

    let surfaces: [AdapterSurface] = [
        AdapterSurface(id: "wechat-tabbar", title: "底部导航栏", symbol: "rectangle.bottomthird.inset.filled",
                       note: "微信 / 通讯录 / 发现 / 我", kind: .tabBar),
        AdapterSurface(id: "wechat-topbar", title: "顶部导航栏", symbol: "rectangle.topthird.inset.filled",
                       note: "标题与搜索、添加入口", kind: .topBar),
        AdapterSurface(id: "wechat-toolbar", title: "聊天工具栏", symbol: "keyboard",
                       note: "语音、输入框、表情与更多按钮", kind: .chatToolbar),
        AdapterSurface(id: "wechat-menu", title: "弹出菜单", symbol: "plus.circle",
                       note: "发起群聊 / 添加朋友 / 扫一扫 / 收付款", kind: .popupMenu),
        AdapterSurface(id: "wechat-profile", title: "个人资料页", symbol: "person.crop.circle",
                       note: "头像、昵称与功能入口列表", kind: .profileCard),
        AdapterSurface(id: "wechat-settings", title: "设置页面", symbol: "gearshape",
                       note: "账号、通用、隐私等设置分组", kind: .settingsList)
    ]
}

// MARK: - 注册表

enum AdapterRegistry {
    /// 当前已适配的目标 App。后续扩展在这里追加即可。
    static let all: [any AppAdapter] = [DouyinAdapter(), WeChatAdapter()]

    static func adapter(for id: String) -> (any AppAdapter)? {
        all.first { $0.id == id }
    }
}
