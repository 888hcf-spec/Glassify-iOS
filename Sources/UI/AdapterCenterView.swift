import SwiftUI

/// 适配中心：每个应用的功能支持矩阵 + 四种运行环境的能力说明。
/// 所有结论如实标注；详细论证见仓库 docs/FEASIBILITY.md。
struct AdapterCenterView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("结论先行：普通签名（全能签自装）下，Glassify 能真实做到的是本机预览、参数配置、检测与打开原 App；把液态玻璃注入抖音 / 微信本身、或在它们之上盖悬浮层，iOS 没有给普通 App 这样的能力。下面的矩阵逐项说明。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Section {
                    NavigationLink {
                        ComponentShowcaseView()
                    } label: {
                        Label("Liquid Glass 组件库", systemImage: "square.grid.3x3.square")
                    }
                } header: {
                    Text("自研组件库")
                } footer: {
                    Text("官方 Liquid Glass API 自研组件（按钮、导航栏、TabBar、面板、面板浮层、工具栏、搜索框、悬浮控件），在 Glassify 内真实运行并绑定玻璃参数；不注入原 App。")
                }

                Section("三种能力（不能混为一谈）") {
                    GradedRow(title: "访问目标 App 文件",
                              grade: .impossible,
                              note: "普通签名无容器访问权限；worse_query / WCLab 类靠沙盒逃逸，本项目不实现。文件访问也不等于界面修改。")
                    GradedRow(title: "让目标 App 读取并应用外部配置",
                              grade: .impossible,
                              note: "抖音 / 微信只应用自己已实现并主动读取的配置；实验配置只开关已有功能，不存在玻璃材质配置项。")
                    GradedRow(title: "让目标 App 加载并渲染自研 UI 组件",
                              grade: .impossible,
                              note: "需要目标 App 进程内运行时接入，普通签名被沙盒与代码签名 / AMFI 禁止；目标 App 无官方 UI 扩展点。")
                }

                Section("功能分级") {
                    GradedRow(title: "官方 Liquid Glass 组件库",
                              grade: .implemented,
                              note: "iOS 26+ 官方 API；iOS 17–25 材质回退（非官方玻璃）。真机待验证。")
                    GradedRow(title: "TabBar 透镜滑动 / 悬浮控件变形",
                              grade: .experimental,
                              note: "glassEffectID + matchedGeometry 官方变形，行为真机待验证。")
                    GradedRow(title: "界面建模预览与玻璃参数",
                              grade: .implemented,
                              note: "每 App 6 个界面，参数真实作用于预览并持久保存。真机待验证。")
                    GradedRow(title: "检测安装 / 打开原 App / 备份恢复 / 诊断",
                              grade: .implemented,
                              note: "URL Scheme、JSON 备份、公开 API 诊断。真机待验证。")
                    GradedRow(title: "注入改抖音 / 微信 UI、悬浮覆盖",
                              grade: .impossible,
                              note: "iOS 27.0.1 普通签名下无合法实现路径，障碍见研究报告。")
                }

                ForEach(AdapterRegistry.all, id: \.id) { adapter in
                    Section("\(adapter.name)功能支持") {
                        CapabilityRow(title: "界面建模预览（Glassify 内）",
                                      supported: true,
                                      note: "按公开界面结构建模，\(adapter.surfaces.count) 个界面可预览。")
                        CapabilityRow(title: "玻璃参数配置",
                                      supported: true,
                                      note: "独立参数，实时作用于预览渲染层并持久保存。")
                        CapabilityRow(title: "检测安装 / 打开原 App",
                                      supported: true,
                                      note: "通过 URL Scheme（\(adapter.urlSchemes.joined(separator: "、"))）。")
                        CapabilityRow(title: "读取原 App 版本与图标",
                                      supported: false,
                                      note: "沙盒隔离，普通 App 读不到其他 App 的信息。")
                        CapabilityRow(title: "访问原 App 容器文件",
                                      supported: false,
                                      note: "普通签名无此权限；且文件访问不等于界面修改。")
                        CapabilityRow(title: "真机注入改 UI",
                                      supported: false,
                                      note: "代码签名与沙盒禁止向其他 App 注入代码。")
                        CapabilityRow(title: "悬浮层覆盖原 App",
                                      supported: false,
                                      note: "iOS 无系统级悬浮窗 API；画中画只支持视频。")
                    }
                }

                Section("四种运行环境能做什么") {
                    environmentRow(name: "普通签名（当前）",
                                   detail: "只能改自己界面；可检测、打开其他 App；不能注入、不能覆盖、不能读容器。Glassify 按这一档提供功能。")
                    environmentRow(name: "App Groups",
                                   detail: "只在同一开发团队的 App 之间共享数据。抖音 / 微信与 Glassify 不是同一团队，对它们无效。")
                    environmentRow(name: "TrollStore",
                                   detail: "依赖 CoreTrust 漏洞，只支持 iOS 17.0 及以下；iOS 27.0.1 无法使用。且即便能装，没有 tweak 加载器也无法运行时改第三方 App 的 UI。")
                    environmentRow(name: "越狱",
                                   detail: "tweak 注入可以运行时改第三方 App 界面，但不在本项目范围，新系统也无公开越狱。")
                }

                Section {
                    NavigationLink {
                        DiagnosticsView()
                    } label: {
                        Label("环境与能力诊断", systemImage: "stethoscope")
                    }
                } footer: {
                    Text("完整报告见仓库 docs/FEASIBILITY.md、docs/WCLAB-RESEARCH.md、docs/ADAPTER-DOUYIN.md、docs/ADAPTER-WECHAT.md。")
                }
            }
            .navigationTitle("适配中心")
        }
    }

    private func environmentRow(name: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(name)
                .font(.subheadline.weight(.semibold))
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 3)
    }
}
