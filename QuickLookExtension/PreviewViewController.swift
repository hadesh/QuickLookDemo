import Cocoa
import Quartz

class PreviewViewController: NSViewController, QLPreviewingController {

    private var scrollView: NSScrollView!
    private var textView: NSTextView!
    private var debugLabel: NSTextField!

    override var nibName: NSNib.Name? { nil }

    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 600, height: 400))
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        let labelHeight: CGFloat = 28
        let contentFrame = NSRect(x: 0, y: 0, width: view.bounds.width, height: view.bounds.height - labelHeight)

        scrollView = NSScrollView(frame: contentFrame)
        scrollView.autoresizingMask = [.width, .height, .minYMargin]
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = true
        scrollView.backgroundColor = .textBackgroundColor

        textView = NSTextView(frame: NSRect(x: 0, y: 0, width: contentFrame.width, height: max(contentFrame.height, 100)))
        textView.autoresizingMask = [.width]
        textView.isEditable = false
        textView.isSelectable = true
        textView.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        textView.textContainerInset = NSSize(width: 12, height: 12)
        textView.drawsBackground = true
        textView.backgroundColor = .textBackgroundColor
        textView.textColor = .textColor

        scrollView.documentView = textView
        view.addSubview(scrollView)

        debugLabel = NSTextField(labelWithString: "🔍 QuickLookDemo - JSON / Code Preview")
        debugLabel.frame = NSRect(x: 10, y: view.bounds.height - labelHeight, width: view.bounds.width - 20, height: labelHeight - 2)
        debugLabel.font = NSFont.boldSystemFont(ofSize: 14)
        debugLabel.textColor = NSColor.systemGreen
        debugLabel.autoresizingMask = [.width, .minYMargin]
        view.addSubview(debugLabel)
    }

    func preparePreviewOfFile(at url: URL, completionHandler handler: @escaping (Error?) -> Void) {
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            DispatchQueue.main.async { [weak self] in
                guard let self = self else {
                    handler(nil)
                    return
                }
                let ext = url.pathExtension.lowercased()
                if ext == "json" || ext == "qldemo" {
                    self.textView.textStorage?.setAttributedString(self.highlightJSON(content))
                } else {
                    self.textView.string = content
                }
                self.textView.scrollToBeginningOfDocument(nil)
                handler(nil)
            }
        } catch {
            DispatchQueue.main.async { handler(error) }
        }
    }

    private func highlightJSON(_ jsonString: String) -> NSAttributedString {
        let font = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.textColor]
        let result = NSMutableAttributedString(string: jsonString, attributes: attrs)
        let keyColor = NSColor(red: 0.55, green: 0.27, blue: 0.68, alpha: 1)
        let stringColor = NSColor(red: 0.15, green: 0.60, blue: 0.15, alpha: 1)
        let numberColor = NSColor(red: 0.96, green: 0.50, blue: 0.09, alpha: 1)
        let boolColor = NSColor(red: 0.00, green: 0.44, blue: 0.85, alpha: 1)
        let nullColor = NSColor.gray
        let ns = jsonString as NSString
        let full = NSRange(location: 0, length: ns.length)

        // 1) 字符串值 ": \"...\"" （支持转义引号），只着色引号内的值部分
        if let re = try? NSRegularExpression(pattern: ":\\s*(\"(?:[^\"\\\\]|\\\\.)*\")", options: []) {
            re.enumerateMatches(in: jsonString, options: [], range: full) { match, _, _ in
                guard let match = match, match.numberOfRanges > 1 else { return }
                let valueRange = match.range(at: 1)
                result.addAttribute(.foregroundColor, value: stringColor, range: valueRange)
            }
        }

        // 2) 键 "\"...\"\s*:"（支持键内转义引号），只着色键部分（含引号）
        if let re = try? NSRegularExpression(pattern: "\"((?:[^\"\\\\]|\\\\.)*)\"\\s*:", options: []) {
            re.enumerateMatches(in: jsonString, options: [], range: full) { match, _, _ in
                guard let match = match, match.numberOfRanges > 1 else { return }
                let keyContentRange = match.range(at: 1)
                let keyLength = 2 + keyContentRange.length
                result.addAttribute(.foregroundColor, value: keyColor, range: NSRange(location: match.range.location, length: keyLength))
            }
        }

        // 3) 数字值（独立词，避免匹配到键或字符串里的数字）
        if let re = try? NSRegularExpression(pattern: ":\\s*(-?\\d+\\.?\\d*(?:[eE][+-]?\\d+)?)\\b", options: []) {
            re.enumerateMatches(in: jsonString, options: [], range: full) { match, _, _ in
                guard let match = match, match.numberOfRanges > 1 else { return }
                let numRange = match.range(at: 1)
                result.addAttribute(.foregroundColor, value: numberColor, range: numRange)
            }
        }

        // 4) true / false
        if let re = try? NSRegularExpression(pattern: ":\\s*(true|false)\\b", options: []) {
            re.enumerateMatches(in: jsonString, options: [], range: full) { match, _, _ in
                guard let match = match, match.numberOfRanges > 1 else { return }
                let wordRange = match.range(at: 1)
                result.addAttribute(.foregroundColor, value: boolColor, range: wordRange)
            }
        }

        // 5) null
        if let re = try? NSRegularExpression(pattern: ":\\s*(null)\\b", options: []) {
            re.enumerateMatches(in: jsonString, options: [], range: full) { match, _, _ in
                guard let match = match, match.numberOfRanges > 1 else { return }
                let wordRange = match.range(at: 1)
                result.addAttribute(.foregroundColor, value: nullColor, range: wordRange)
            }
        }

        return result
    }
}
