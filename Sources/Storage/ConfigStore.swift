import Foundation

/// 备份文件格式（JSON）。导入时校验 version，旧版本可向前兼容。
struct BackupPayload: Codable {
    var version: Int
    var exportedAt: Date
    var configs: [String: GlassConfig]
    var enabledAdapterIDs: [String]
}

enum BackupError: LocalizedError {
    case invalidFile
    case unsupportedVersion(Int)

    var errorDescription: String? {
        switch self {
        case .invalidFile:
            return "文件内容不是有效的 Glassify 配置备份。"
        case .unsupportedVersion(let version):
            return "备份版本 \(version) 高于当前 App 支持的版本，请先升级 Glassify。"
        }
    }
}

/// 配置持久化：每个目标 App 一份 GlassConfig + 适配启用状态，
/// 以 JSON 存入 UserDefaults。备份恢复走同一份数据结构。
@MainActor
final class ConfigStore: ObservableObject {
    @Published private(set) var configs: [String: GlassConfig] = [:]
    @Published private(set) var enabledAdapterIDs: Set<String> = []

    private let configsKey = "glassify.configs.v1"
    private let enabledKey = "glassify.enabledAdapters.v1"
    private let backupVersion = 1

    init() {
        load()
    }

    // MARK: 读取与更新

    func config(for adapterID: String) -> GlassConfig {
        configs[adapterID] ?? .standard
    }

    func update(_ config: GlassConfig, for adapterID: String) {
        configs[adapterID] = config
        save()
    }

    func reset(for adapterID: String) {
        configs[adapterID] = .standard
        save()
    }

    func isEnabled(_ adapterID: String) -> Bool {
        enabledAdapterIDs.contains(adapterID)
    }

    func setEnabled(_ enabled: Bool, for adapterID: String) {
        if enabled {
            enabledAdapterIDs.insert(adapterID)
        } else {
            enabledAdapterIDs.remove(adapterID)
        }
        save()
    }

    // MARK: 备份与恢复

    func exportData() throws -> Data {
        let payload = BackupPayload(
            version: backupVersion,
            exportedAt: Date(),
            configs: configs,
            enabledAdapterIDs: Array(enabledAdapterIDs).sorted()
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(payload)
    }

    func importData(_ data: Data) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let payload: BackupPayload
        do {
            payload = try decoder.decode(BackupPayload.self, from: data)
        } catch {
            throw BackupError.invalidFile
        }
        if payload.version > backupVersion {
            throw BackupError.unsupportedVersion(payload.version)
        }
        configs = payload.configs
        enabledAdapterIDs = Set(payload.enabledAdapterIDs)
        save()
    }

    // MARK: UserDefaults 持久化

    private func load() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: configsKey),
           let decoded = try? JSONDecoder().decode([String: GlassConfig].self, from: data) {
            configs = decoded
        }
        if let saved = defaults.array(forKey: enabledKey) as? [String] {
            enabledAdapterIDs = Set(saved)
        } else {
            // 首次启动：两个首发适配默认启用。
            enabledAdapterIDs = Set(AdapterRegistry.all.map { $0.id })
        }
    }

    private func save() {
        let defaults = UserDefaults.standard
        if let data = try? JSONEncoder().encode(configs) {
            defaults.set(data, forKey: configsKey)
        }
        defaults.set(Array(enabledAdapterIDs).sorted(), forKey: enabledKey)
    }
}
