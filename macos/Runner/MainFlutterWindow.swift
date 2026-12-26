import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    var windowFrame = self.frame
    // Fit the screen, centred, never smaller than the designed layout.
    if let area = NSScreen.main?.visibleFrame {
      let width = min(1400, area.width * 0.94)
      let height = min(900, area.height * 0.94)
      windowFrame = NSRect(x: area.midX - width / 2, y: area.midY - height / 2,
                           width: width, height: height)
    }
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.contentMinSize = NSSize(width: 860, height: 600)
    self.title = "Flutter Build Studio"

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
