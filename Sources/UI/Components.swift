import SwiftUI
import UIKit

/// Glassify 自绘的应用徽章（渐变 + SF Symbol + 玻璃高光），
/// 不是、也不冒充抖音 / 微信的原图标。
struct AppBadge: View {
    let adapter: any AppAdapter
    var size: CGFloat = 52

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
            .fill(LinearGradient(colors: adapter.badgeGradient,
                                 startPoint: .topLeading,
                                 endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: adapter.badgeSymbol)
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .overlay {
                RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.35), Color.white.opacity(0)],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                    .stroke(Color.white.opacity(0.35), lineWidth: 1)
            }
    }
}

/// 小状态标签。
struct StatusPill: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.14), in: Capsule())
    }
}

/// 能力矩阵的一行：功能名 + 已支持/不支持 + 原因。
struct CapabilityRow: View {
    let title: String
    let supported: Bool
    let note: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: supported ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(supported ? Color.green : Color.secondary)
                .font(.system(size: 17))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                Text(note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            StatusPill(text: supported ? "已支持" : "不支持",
                       color: supported ? .green : .secondary)
        }
        .padding(.vertical, 4)
    }
}

/// 功能分级。已验证只给真正验证过的；真机行为未测的一律另注真机待验证。
enum FeatureGrade: String {
    case implemented = "已实现"
    case verified = "已验证"
    case experimental = "实验性"
    case impossible = "不可实现"

    var color: Color {
        switch self {
        case .implemented: return .blue
        case .verified: return .green
        case .experimental: return .orange
        case .impossible: return .secondary
        }
    }

    var symbol: String {
        switch self {
        case .implemented: return "hammer.fill"
        case .verified: return "checkmark.seal.fill"
        case .experimental: return "flask.fill"
        case .impossible: return "xmark.circle.fill"
        }
    }
}

/// 分级矩阵的一行：功能名 + 分级标签 + 说明。
struct GradedRow: View {
    let title: String
    let grade: FeatureGrade
    let note: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: grade.symbol)
                .foregroundStyle(grade.color)
                .font(.system(size: 17))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                Text(note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            StatusPill(text: grade.rawValue, color: grade.color)
        }
        .padding(.vertical, 4)
    }
}

/// 系统分享表（用于导出配置备份）。
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
    }
}
