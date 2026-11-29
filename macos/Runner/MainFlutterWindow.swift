import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.minSize = NSSize(width: 380, height: 560)
    setContentSize(NSSize(width: 440, height: 720))
    title = "Bing 4All"

    RegisterGeneratedPlugins(registry: flutterViewController)
    MacosBridge.register(
      with: flutterViewController.registrar(forPlugin: "MacosBridge")
    )

    super.awakeFromNib()
  }
}
