import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let pendingRequestURL = URL(fileURLWithPath: "/tmp/codexRightMouse.request")

    func applicationWillFinishLaunching(_ notification: Notification) {
        log("applicationWillFinishLaunching")
        NSAppleEventManager.shared().setEventHandler(
            self,
            andSelector: #selector(handleURLEvent(_:withReplyEvent:)),
            forEventClass: AEEventClass(kInternetEventClass),
            andEventID: AEEventID(kAEGetURL)
        )
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        log("applicationDidFinishLaunching")
        NSApp.setActivationPolicy(.accessory)
        processPendingRequest()
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.processPendingRequest()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        log("applicationShouldHandleReopen")
        processPendingRequest()
        return false
    }

    @objc private func handleURLEvent(_ event: NSAppleEventDescriptor, withReplyEvent replyEvent: NSAppleEventDescriptor) {
        log("handleURLEvent received")
        guard
            let urlString = event.paramDescriptor(forKeyword: keyDirectObject)?.stringValue,
            let url = URL(string: urlString),
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
            let path = components.queryItems?.first(where: { $0.name == "path" })?.value,
            !path.isEmpty
        else {
            log("handleURLEvent failed to parse direct object")
            return
        }

        log("opening path: \(path)")
        openIterm(at: path)
    }

    private func openIterm(at path: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        process.arguments = ["-a", "/Applications/iTerm.app", path]
        do {
            try process.run()
            process.waitUntilExit()
            log("open exited with status: \(process.terminationStatus)")
        } catch {
            log("open failed: \(error)")
        }
    }

    private func processPendingRequest() {
        guard FileManager.default.fileExists(atPath: pendingRequestURL.path) else {
            return
        }

        do {
            let path = try String(contentsOf: pendingRequestURL, encoding: .utf8)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            try? FileManager.default.removeItem(at: pendingRequestURL)

            guard !path.isEmpty else {
                log("pending request was empty")
                return
            }

            log("pending request path: \(path)")
            openIterm(at: path)
        } catch {
            log("failed to process pending request: \(error)")
        }
    }

    private func log(_ message: String) {
        let line = "\(Date()) \(message)\n"
        let url = URL(fileURLWithPath: "/tmp/codexRightMouse.app.log")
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
