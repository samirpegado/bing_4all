import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  private var statusItem: NSStatusItem?

  override func applicationDidFinishLaunching(_ notification: Notification) {
    super.applicationDidFinishLaunching(notification)
    setupStatusItem()
  }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return false
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  private func setupStatusItem() {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    if let button = item.button {
      let image = NSImage(named: "MenuBarIcon")
      image?.isTemplate = true
      button.image = image
      button.toolTip = "Bing 4All"
      button.target = self
      button.action = #selector(statusItemClicked(_:))
      button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }
    statusItem = item
  }

  @objc private func statusItemClicked(_ sender: Any?) {
    guard let event = NSApp.currentEvent else {
      toggleWindow()
      return
    }
    if event.type == .rightMouseUp {
      let menu = NSMenu()
      menu.addItem(NSMenuItem(
        title: "Mostrar / ocultar",
        action: #selector(toggleWindow),
        keyEquivalent: ""
      ))
      menu.addItem(.separator())
      menu.addItem(NSMenuItem(
        title: "Sair",
        action: #selector(quitApp),
        keyEquivalent: "q"
      ))
      statusItem?.menu = menu
      statusItem?.button?.performClick(nil)
      statusItem?.menu = nil
      return
    }
    toggleWindow()
  }

  @objc private func toggleWindow() {
    guard let window = flutterWindow() else { return }
    if window.isVisible {
      window.orderOut(nil)
    } else {
      NSApp.activate(ignoringOtherApps: true)
      window.makeKeyAndOrderFront(nil)
    }
  }

  @objc private func quitApp() {
    NSApp.terminate(nil)
  }

  private func flutterWindow() -> NSWindow? {
    NSApp.windows.first { $0.contentViewController is FlutterViewController }
  }
}
