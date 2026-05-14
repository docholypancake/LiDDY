import Foundation

struct HelperState: Codable {
    var engaged: Bool
    var lastHeartbeat: Date
}

final class StateStore {
    private let url = URL(fileURLWithPath: HelperConstants.stateFilePath)
    private let fm = FileManager.default

    init() {
        try? fm.createDirectory(at: url.deletingLastPathComponent(),
                                withIntermediateDirectories: true,
                                attributes: [.posixPermissions: 0o755])
    }

    func load() -> HelperState? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? PropertyListDecoder().decode(HelperState.self, from: data)
    }

    func save(_ state: HelperState) {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        guard let data = try? encoder.encode(state) else { return }
        let tmp = url.appendingPathExtension("tmp")
        try? data.write(to: tmp, options: .atomic)
        _ = try? fm.replaceItemAt(url, withItemAt: tmp)
    }

    func clear() {
        try? fm.removeItem(at: url)
    }
}
