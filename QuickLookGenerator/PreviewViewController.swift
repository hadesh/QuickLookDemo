import Cocoa
import Quartz

class PreviewViewController: NSViewController, QLPreviewingController {

    private var textView: NSTextView!
    
    // JSON Syntax Highlighting Colors
    private let keyColor = NSColor(red: 0.55, green: 0.27, blue: 0.68, alpha: 1.0)
    private let stringColor = NSColor(red: 0.15, green: 0.60, blue: 0.15, alpha: 1.0)
    private let numberColor = NSColor(red: 0.96, green: 0.50, blue: 0.09, alpha: 1.0)
    private let boolColor = NSColor(red: 0.00, green: 0.44, blue: 0.85, alpha: 1.0)
    private let nullColor = NSColor(red: 0.50, green: 0.50, blue: 0.50, alpha: 1.0)
    private let bracketColor = NSColor(red: 0.20, green: 0.20, blue: 0.20, alpha: 1.0)

    override var nibName: NSNib.Name? {
        return nil
    }

    override func loadView() {
        self.view = NSView(frame: NSRect(x: 0, y: 0, width: 600, height: 400))
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        // Debug label
        let debugLabel = NSTextField(labelWithString: "🔍 QLGenerator Active - JSON Preview")
        debugLabel.frame = NSRect(x: 10, y: view.bounds.height - 30, width: view.bounds.width - 20, height: 25)
        debugLabel.font = NSFont.boldSystemFont(ofSize: 14)
        debugLabel.textColor = NSColor.systemOrange
        view.addSubview(debugLabel)
        
        // Scroll view
        let scrollView = NSScrollView(frame: view.bounds)
        scrollView.autoresizingMask = [.width, .height]
        scrollView.hasVerticalScroller = true
        
        // Text view
        let textFrame = NSRect(x: 0, y: 0, width: scrollView.contentView.bounds.width, height: scrollView.contentView.bounds.height - 35)
        textView = NSTextView(frame: textFrame)
        textView.autoresizingMask = [.width]
        textView.isEditable = false
        textView.isSelectable = true
        textView.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        textView.textContainerInset = NSSize(width: 16, height: 16)
        
        scrollView.documentView = textView
        view.addSubview(scrollView)
    }

    func preparePreviewOfFile(at url: URL, completionHandler handler: @escaping (Error?) -> Void) {
        NSLog("QLGenerator: preparePreviewOfFile called for: \(url.path)")
        
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            NSLog("QLGenerator: Read \(content.count) characters")
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                
                let fileExtension = url.pathExtension.lowercased()
                if fileExtension == "json" {
                    let attributedString = self.highlightJSON(content)
                    self.textView.textStorage?.setAttributedString(attributedString)
                    NSLog("QLGenerator: Applied JSON highlighting")
                } else {
                    self.textView.string = content
                }
            }
            
            handler(nil)
        } catch {
            NSLog("QLGenerator: Error: \(error.localizedDescription)")
            handler(nil)
        }
    }

    private func highlightJSON(_ jsonString: String) -> NSAttributedString {
        let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        let defaultAttrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.textColor]
        
        let result = NSMutableAttributedString(string: jsonString, attributes: defaultAttrs)
        
        // Keys
        if let regex = try? NSRegularExpression(pattern: "\"[^\"\\\\]*(?:\\\\.[^\"\\\\]*)*\"\\s*:", options: []) {
            let matches = regex.matches(in: jsonString, options: [], range: NSRange(location: 0, length: jsonString.utf16.count))
            for match in matches {
                var r = match.range
                if r.length > 1 { r.length -= 1 }
                result.addAttribute(.foregroundColor, value: keyColor, range: r)
            }
        }
        
        // String values
        if let regex = try? NSRegularExpression(pattern: ":\\s*\"[^\"\\\\]*(?:\\\\.[^\"\\\\]*)*\"", options: []) {
            let matches = regex.matches(in: jsonString, options: [], range: NSRange(location: 0, length: jsonString.utf16.count))
            for match in matches {
                if let range = Range(match.range, in: jsonString) {
                    let str = String(jsonString[range])
                    if let colon = str.firstIndex(of: ":") {
                        let after = str[str.index(after: colon)...].trimmingCharacters(in: .whitespaces)
                        if let pos = str.distance(from: str.startIndex, to: colon) as Int? {
                            let r = NSRange(location: match.range.location + pos + 1, length: after.utf16.count)
                            result.addAttribute(.foregroundColor, value: stringColor, range: r)
                        }
                    }
                }
            }
        }
        
        // Numbers
        if let regex = try? NSRegularExpression(pattern: ":\\s*-?\\d+\\.?\\d*(?:[eE][+-]?\\d+)?", options: []) {
            let matches = regex.matches(in: jsonString, options: [], range: NSRange(location: 0, length: jsonString.utf16.count))
            for match in matches {
                if let range = Range(match.range, in: jsonString) {
                    let str = String(jsonString[range])
                    if let colon = str.firstIndex(of: ":") {
                        let after = str[str.index(after: colon)...].trimmingCharacters(in: .whitespaces)
                        if let pos = str.distance(from: str.startIndex, to: colon) as Int? {
                            let r = NSRange(location: match.range.location + pos + 1, length: after.utf16.count)
                            result.addAttribute(.foregroundColor, value: numberColor, range: r)
                        }
                    }
                }
            }
        }
        
        // Booleans
        if let regex = try? NSRegularExpression(pattern: ":\\s*(?:true|false)", options: []) {
            let matches = regex.matches(in: jsonString, options: [], range: NSRange(location: 0, length: jsonString.utf16.count))
            for match in matches {
                if let range = Range(match.range, in: jsonString) {
                    let str = String(jsonString[range])
                    if let colon = str.firstIndex(of: ":") {
                        let after = str[str.index(after: colon)...].trimmingCharacters(in: .whitespaces)
                        if let pos = str.distance(from: str.startIndex, to: colon) as Int? {
                            let r = NSRange(location: match.range.location + pos + 1, length: after.utf16.count)
                            result.addAttribute(.foregroundColor, value: boolColor, range: r)
                        }
                    }
                }
            }
        }
        
        // Null
        if let regex = try? NSRegularExpression(pattern: ":\\s*null", options: []) {
            let matches = regex.matches(in: jsonString, options: [], range: NSRange(location: 0, length: jsonString.utf16.count))
            for match in matches {
                if let range = Range(match.range, in: jsonString) {
                    let str = String(jsonString[range])
                    if let colon = str.firstIndex(of: ":") {
                        let after = str[str.index(after: colon)...].trimmingCharacters(in: .whitespaces)
                        if let pos = str.distance(from: str.startIndex, to: colon) as Int? {
                            let r = NSRange(location: match.range.location + pos + 1, length: after.utf16.count)
                            result.addAttribute(.foregroundColor, value: nullColor, range: r)
                        }
                    }
                }
            }
        }
        
        // Brackets
        if let regex = try? NSRegularExpression(pattern: "[\\{\\}\\[\\]]", options: []) {
            let matches = regex.matches(in: jsonString, options: [], range: NSRange(location: 0, length: jsonString.utf16.count))
            for match in matches {
                result.addAttribute(.foregroundColor, value: bracketColor, range: match.range)
            }
        }
        
        return result
    }
}
