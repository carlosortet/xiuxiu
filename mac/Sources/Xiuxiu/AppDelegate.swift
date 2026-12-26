import AppKit
import AVFoundation
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    let store = PhraseStore()
    let tracker = LipTracker()
    lazy var session = SessionController(store: store, tracker: tracker)
    lazy var recorder = TrainingRecorder(session: session)
    private var statusItem: NSStatusItem!
    private var trainingWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "👄"

        let menu = NSMenu()
        menu.addItem(item("Llegir llavis   ⌃⌥Espai", #selector(toggleReading)))
        menu.addItem(item("Les meves frases…", #selector(openTraining)))
        menu.addItem(item("Revisa els permisos", #selector(checkPermissions)))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Surt de Xiuxiu", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu

        HotKeys.shared.install { [weak self] id in self?.session.hotKey(id) }
        checkPermissions()
        if store.phrases.isEmpty { openTraining() }
    }

    private func item(_ title: String, _ action: Selector) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: action, keyEquivalent: "")
        i.target = self
        return i
    }

    @objc func toggleReading() { session.hotKey(.main) }

    @objc func openTraining() {
        if trainingWindow == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 620, height: 480),
                             styleMask: [.titled, .closable, .resizable, .miniaturizable],
                             backing: .buffered, defer: false)
            w.title = "Xiuxiu · Les meves frases"
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: TrainingView(store: store, rec: recorder))
            w.center()
            trainingWindow = w
        }
        trainingWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func checkPermissions() {
        if AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
            AVCaptureDevice.requestAccess(for: .video) { _ in }
        }
        if !TextInserter.trusted { TextInserter.promptTrust() }
    }
}
