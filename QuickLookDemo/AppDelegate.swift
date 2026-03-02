import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    var mainWindow: NSWindow?
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Create main window
        let windowRect = NSRect(x: 0, y: 0, width: 500, height: 320)
        mainWindow = NSWindow(
            contentRect: windowRect,
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        mainWindow?.title = "QuickLookDemo - Debug"
        mainWindow?.center()
        
        let contentView = NSView(frame: windowRect)
        
        // Title
        let titleLabel = NSTextField(labelWithString: "Quick Look Extension Debug")
        titleLabel.frame = NSRect(x: 20, y: 270, width: 460, height: 30)
        titleLabel.font = NSFont.boldSystemFont(ofSize: 18)
        contentView.addSubview(titleLabel)
        
        // Instructions
        let text = """
        Testing Instructions:
        
        1. Click 'Open Test File' below
        2. Select test.json in Finder
        3. Press SPACEBAR to preview
        4. Look for a GREEN HEADER in the preview:
           "🔍 QuickLookDemo Extension Active"
        
        If you DON'T see the green header, the extension
        is NOT being loaded by Quick Look.
        
        Check Console.app for "QuickLookDemo" log messages!
        """
        let instructionsLabel = NSTextField(wrappingLabelWithString: text)
        instructionsLabel.frame = NSRect(x: 20, y: 100, width: 460, height: 160)
        instructionsLabel.font = NSFont.systemFont(ofSize: 12)
        contentView.addSubview(instructionsLabel)
        
        // Buttons
        let testButton = NSButton(title: "Open Test File", target: self, action: #selector(openTestFile))
        testButton.frame = NSRect(x: 20, y: 30, width: 140, height: 30)
        testButton.bezelStyle = .rounded
        contentView.addSubview(testButton)
        
        let consoleButton = NSButton(title: "Open Console", target: self, action: #selector(openConsole))
        consoleButton.frame = NSRect(x: 170, y: 30, width: 120, height: 30)
        consoleButton.bezelStyle = .rounded
        contentView.addSubview(consoleButton)
        
        mainWindow?.contentView = contentView
        mainWindow?.makeKeyAndOrderFront(nil)
    }
    
    @objc func openTestFile() {
        let testFile = NSHomeDirectory() + "/Desktop/test.json"
        if !FileManager.default.fileExists(atPath: testFile) {
            try? """
            {
                "name": "test",
                "value": 123,
                "enabled": true,
                "data": null
            }
            """.write(toFile: testFile, atomically: true, encoding: .utf8)
        }
        NSWorkspace.shared.selectFile(testFile, inFileViewerRootedAtPath: NSHomeDirectory() + "/Desktop")
    }
    
    @objc func openConsole() {
        NSWorkspace.shared.launchApplication("Console")
    }

    func applicationWillTerminate(_ aNotification: Notification) {}
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { return true }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { return true }
}
