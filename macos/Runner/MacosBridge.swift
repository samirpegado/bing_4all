import Cocoa
import FlutterMacOS
import ServiceManagement

/// Native macOS capabilities used from Dart via Method Channel.
final class MacosBridge: NSObject, FlutterPlugin {
  static let channelName = "bing_4all/macos"

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger
    )
    let instance = MacosBridge()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "setWallpaper":
      setWallpaper(call.arguments, result: result)
    case "listMonitors":
      result(listMonitors())
    case "detectEnvironment":
      result("macos")
    case "setLoginItemEnabled":
      setLoginItemEnabled(call.arguments, result: result)
    case "isLoginItemEnabled":
      isLoginItemEnabled(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func setWallpaper(_ arguments: Any?, result: FlutterResult) {
    guard let args = arguments as? [String: Any],
          let path = args["path"] as? String else {
      result(FlutterError(code: "bad_args", message: "path obrigatório", details: nil))
      return
    }

    let allMonitors = args["allMonitors"] as? Bool ?? true
    guard FileManager.default.fileExists(atPath: path) else {
      result(FlutterError(
        code: "not_found",
        message: "Arquivo não encontrado: \(path)",
        details: nil
      ))
      return
    }

    let url = URL(fileURLWithPath: path)
    let options: [NSWorkspace.DesktopImageOptionKey: Any] = [
      .imageScaling: NSNumber(value: NSImageScaling.scaleProportionallyUpOrDown.rawValue),
      .allowClipping: true,
    ]

    let screens: [NSScreen]
    if allMonitors {
      screens = NSScreen.screens
    } else if let main = NSScreen.main {
      screens = [main]
    } else {
      screens = NSScreen.screens
    }

    guard !screens.isEmpty else {
      result(FlutterError(
        code: "no_screen",
        message: "Nenhum monitor encontrado",
        details: nil
      ))
      return
    }

    do {
      for screen in screens {
        try NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: options)
      }
      result(nil)
    } catch {
      result(FlutterError(
        code: "apply_failed",
        message: error.localizedDescription,
        details: nil
      ))
    }
  }

  private func listMonitors() -> [[String: Any]] {
    let mainId = NSScreen.main.flatMap(screenNumber)
    return NSScreen.screens.enumerated().map { index, screen in
      let id = screenNumber(screen) ?? "\(index)"
      let name = screen.localizedName.isEmpty ? "Monitor \(index + 1)" : screen.localizedName
      return [
        "id": id,
        "name": name,
        "isPrimary": id == mainId,
      ]
    }
  }

  private func screenNumber(_ screen: NSScreen) -> String? {
    guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
      return nil
    }
    return number.stringValue
  }

  private func setLoginItemEnabled(_ arguments: Any?, result: FlutterResult) {
    let enabled: Bool
    if let args = arguments as? [String: Any], let value = args["enabled"] as? Bool {
      enabled = value
    } else if let value = arguments as? Bool {
      enabled = value
    } else {
      result(FlutterError(code: "bad_args", message: "enabled obrigatório", details: nil))
      return
    }

    if #available(macOS 13.0, *) {
      do {
        let service = SMAppService.mainApp
        if enabled {
          if service.status != .enabled {
            try service.register()
          }
        } else if service.status != .notRegistered {
          try service.unregister()
        }
        result(nil)
      } catch {
        result(FlutterError(
          code: "login_item_failed",
          message: error.localizedDescription,
          details: nil
        ))
      }
    } else {
      result(FlutterError(
        code: "unsupported",
        message: "SMAppService requer macOS 13+",
        details: nil
      ))
    }
  }

  private func isLoginItemEnabled(result: FlutterResult) {
    if #available(macOS 13.0, *) {
      result(SMAppService.mainApp.status == .enabled)
    } else {
      result(false)
    }
  }
}
