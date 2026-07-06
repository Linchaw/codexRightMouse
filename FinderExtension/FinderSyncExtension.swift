import Cocoa
import FinderSync

@objc(FinderSyncExtension)
final class FinderSyncExtension: FIFinderSync {
    override init() {
        super.init()
        log("extension init")
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/")]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu {
        log("menu requested: \(menuKind.rawValue)")
        let menu = NSMenu(title: "")

        if menuKind == .contextualMenuForContainer || menuKind == .contextualMenuForItems {
            let openItem = NSMenuItem(
                title: "Open in iTerm2",
                action: #selector(openInIterm2(_:)),
                keyEquivalent: ""
            )
            openItem.target = self
            menu.addItem(openItem)

            let copyItem = NSMenuItem(
                title: "复制当前路径",
                action: #selector(copyCurrentPath(_:)),
                keyEquivalent: ""
            )
            copyItem.target = self
            menu.addItem(copyItem)
        }

        return menu
    }

    @objc private func openInIterm2(_ sender: Any?) {
        let targetURL = currentDirectoryURL()
        log("action target: \(targetURL.path)")

        openItermDirectly(at: targetURL)
    }

    @objc private func copyCurrentPath(_ sender: Any?) {
        let targetURL = currentDirectoryURL()
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(targetURL.path, forType: .string)
        log("copied path: \(targetURL.path)")
    }

    private func openItermDirectly(at targetURL: URL) {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true

        NSWorkspace.shared.open(
            [targetURL],
            withApplicationAt: URL(fileURLWithPath: "/Applications/iTerm.app"),
            configuration: configuration
        ) { [weak self] app, error in
            if let error {
                self?.log("direct iTerm open failed: \(error)")
                self?.openViaHelper(at: targetURL)
            } else {
                self?.log("direct iTerm open succeeded: \(app?.bundleIdentifier ?? "unknown")")
            }
        }
    }

    private func openViaHelper(at targetURL: URL) {
        var components = URLComponents()
        components.scheme = "codexrightmouse"
        components.host = "open"
        components.queryItems = [URLQueryItem(name: "path", value: targetURL.path)]

        if let url = components.url {
            let didOpen = NSWorkspace.shared.open(url)
            log("fallback helper url opened: \(didOpen)")
        } else {
            log("failed to build fallback helper url")
        }
    }

    private func directoryURL(for url: URL?) -> URL? {
        guard let url else {
            return nil
        }

        var isDirectory: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue {
            return url
        }

        return url.deletingLastPathComponent()
    }

    private func currentDirectoryURL() -> URL {
        let controller = FIFinderSyncController.default()
        let selectedURL = controller.selectedItemURLs()?.first
        return directoryURL(for: selectedURL) ?? controller.targetedURL() ?? URL(fileURLWithPath: NSHomeDirectory())
    }

    private func log(_ message: String) {
        let line = "\(Date()) \(message)\n"
        let url = URL(fileURLWithPath: "/tmp/codexRightMouse.extension.log")
        if let data = line.data(using: .utf8) {
            if FileManager.default.fileExists(atPath: url.path),
               let handle = try? FileHandle(forWritingTo: url) {
                try? handle.seekToEnd()
                try? handle.write(contentsOf: data)
                try? handle.close()
            } else {
                try? data.write(to: url)
            }
        }
    }
}
