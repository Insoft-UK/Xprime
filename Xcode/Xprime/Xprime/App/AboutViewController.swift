// The MIT License (MIT)
//
// Copyright (c) 2025-2026 Insoft.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the Software), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED AS IS, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

// 🚧 In Progress: OPEN TO FURTHER IMPROVEMENTS

import Cocoa

final class AboutViewController: NSViewController {
    @IBOutlet weak var Version: NSTextField!
    @IBOutlet weak var Tools: NSTextField!
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let bundleShortVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "26.0"
        Version.stringValue = "Version \(bundleShortVersion)"
        toolsVersionInfo()
    }
    
    override func viewDidAppear() {
        super.viewDidAppear()
        
        
        guard let window = view.window else { return }
        
        // Make window background transparent
        window.isOpaque = false
        window.backgroundColor = .clear
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.styleMask.insert(.fullSizeContentView)
        window.styleMask = [.borderless]
        
      
        window.center()
        window.level = .floating
        window.hasShadow = false
        
        if let contentView = window.contentView {
            // Add blur view behind content
            let blurView = NSVisualEffectView(frame: contentView.bounds)
            blurView.autoresizingMask = [.width, .height]
            blurView.material = .hudWindow
            blurView.blendingMode = .behindWindow
            blurView.state = .active
            
            
            final class PassthroughView: NSView {
                override func hitTest(_ point: NSPoint) -> NSView? {
                    nil
                }
            }
            
            contentView.addSubview(blurView, positioned: .below, relativeTo: nil)
            
            contentView.wantsLayer = true
            if let layer = contentView.layer {
                layer.cornerRadius = 16
                layer.masksToBounds = true
                layer.borderWidth = 0.0
                layer.borderColor = NSColor(white: 0.5, alpha: 0.15).cgColor
            }
        }
        
        func findTextField(
            in view: NSView,
            identifier: NSUserInterfaceItemIdentifier
        ) -> NSTextField? {
            if let textField = view as? NSTextField,
               textField.identifier == identifier {
                return textField
            }

            for subview in view.subviews {
                if let result = findTextField(in: subview, identifier: identifier) {
                    return result
                }
            }

            return nil
        }
    
        
        if let uuid = findTextField(
            in: view,
            identifier: NSUserInterfaceItemIdentifier("UUID")
        ) {
            uuid.stringValue = AppUUID.get(companyName: "Insoft")
        }
        
        

    }
    
    override func mouseDown(with event: NSEvent) {
        if event.modifierFlags.contains(.option) {
            let bundleShortVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "26.0"
            let bundleVersion = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "0"
            Version.stringValue = "Version \(bundleShortVersion).\(bundleVersion)"
            toolsBuildInfo()
            return
        }
        self.view.window?.close()
    }
    
    override func mouseUp(with event: NSEvent) {
        let bundleShortVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "26.0"
        Version.stringValue = "Version \(bundleShortVersion)"
        toolsVersionInfo()
    }
    
    private func toolsVersionInfo() {
        let tools = [
            ("HP PPL+", "hpppl+"),
            ("GROB", "grob"),
            ("HP NOTE", "hpnote"),
            ("HP FONT", "hpfont"),
            ("PYTHON MINIFY", "pymin")
        ]

        Tools.stringValue = tools
            .map { "\($0.0) \(version(forTool: $0.1))" }
            .joined(separator: " - ")
    }
    
    private func toolsBuildInfo() {
        let tools = [
            ("HP PPL+", "hpppl+"),
            ("GROB", "grob"),
            ("HP NOTE", "hpnote"),
            ("HP FONT", "hpfont"),
            ("PYTHON MINIFY", "pymin")
        ]

        Tools.stringValue = tools
            .map { "\($0.0) \(build(forTool: $0.1))" }
            .joined(separator: " - ")
    }
    
    private func version(forTool tool: String) -> String {
        let command = "\(ToolchainPaths.bin)/\(tool)"
        let version = ProcessRunner.run(
            executable: URL(fileURLWithPath: command),
            arguments: ["--version"]
        )
        
        var text = version.out ?? "MISSING!"
        
        if text.hasSuffix("\n") {
            text.removeLast()
        }
        
        return text
    }
    
    private func build(forTool tool: String) -> String {
        let command = "\(ToolchainPaths.bin)/\(tool)"
        let version = ProcessRunner.run(
            executable: URL(fileURLWithPath: command),
            arguments: ["--build"]
        )
        
        var text = version.out ?? "MISSING!"
        
        if text.hasSuffix("\n") {
            text.removeLast()
        }
        
        return text
    }
}

