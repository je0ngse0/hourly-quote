import AppKit

@MainActor
final class QuoteApp: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let quotes = HourlyQuote()
    private var timer: Timer?
    private var currentText = ""

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let button = statusItem.button {
            let icon = NSImage(systemSymbolName: "sparkles", accessibilityDescription: nil)
            icon?.isTemplate = true
            button.image = icon
            button.imagePosition = .imageLeading
        }

        let menu = NSMenu()
        menu.delegate = self
        let copyItem = menu.addItem(withTitle: "문구 복사", action: #selector(copyQuote), keyEquivalent: "")
        copyItem.target = self
        menu.addItem(.separator())
        let quitItem = menu.addItem(withTitle: "힘나는 한마디 종료", action: #selector(quit), keyEquivalent: "")
        quitItem.target = self
        statusItem.menu = menu

        for name in [NSNotification.Name.NSSystemClockDidChange, .NSSystemTimeZoneDidChange] {
            NotificationCenter.default.addObserver(self, selector: #selector(environmentChanged), name: name, object: nil)
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(environmentChanged), name: NSWorkspace.didWakeNotification, object: nil
        )
        refresh()
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        refresh()
    }

    private func refresh() {
        let quote = quotes.current(at: Date())
        currentText = quote.text
        statusItem.button?.title = quote.text
        statusItem.button?.toolTip = quote.text
        statusItem.button?.setAccessibilityLabel("힘나는 한마디. \(quote.text)")

        timer?.invalidate()
        let next = Timer(
            fireAt: quote.nextUpdate, interval: 0,
            target: self, selector: #selector(refreshFromTimer), userInfo: nil, repeats: false
        )
        RunLoop.main.add(next, forMode: .common)
        timer = next
    }

    @objc nonisolated private func environmentChanged(_ notification: Notification) {
        Task { @MainActor in self.refresh() }
    }

    @objc private func refreshFromTimer(_ timer: Timer) {
        refresh()
    }

    @objc private func copyQuote() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(currentText, forType: .string)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = QuoteApp()
app.delegate = delegate
app.run()
