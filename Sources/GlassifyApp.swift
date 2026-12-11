import SwiftUI

/// Glassify 入口：五页原生导航（首页 / 应用 / 效果 / 适配 / 设置）。
@main
struct GlassifyApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            TabView {
                HomeView()
                    .tabItem {
                        Label("首页", systemImage: "house.fill")
                    }
                AppsView()
                    .tabItem {
                        Label("应用", systemImage: "square.grid.2x2.fill")
                    }
                NavigationStack {
                    EffectsView()
                }
                .tabItem {
                    Label("效果", systemImage: "slider.horizontal.3")
                }
                AdapterCenterView()
                    .tabItem {
                        Label("适配", systemImage: "checkmark.shield.fill")
                    }
                SettingsView()
                    .tabItem {
                        Label("设置", systemImage: "gearshape.fill")
                    }
            }
            .environmentObject(appState)
            .environmentObject(appState.store)
            .environmentObject(appState.diagnostics)
        }
    }
}
