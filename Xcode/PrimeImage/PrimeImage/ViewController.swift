// The MIT License (MIT)
//
// Copyright (c) 2026 Insoft.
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

import Cocoa
import UniformTypeIdentifiers

final class ViewController: NSViewController {
    private var imageURL: URL?
    private var image: NSImage?
    private var isOpenPanelPresented = false
    private var isSavePanelPresented = false
    
    private var updateManager: UpdateManager!
    private var G = 0
    
    @IBOutlet var dimgrobMenu: NSMenu!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupActions()
    }
    
    override func viewDidAppear() {
        super.viewDidAppear()
        
        guard let window = view.window else { return }
        
        window.isOpaque = false
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.styleMask = [.titled, .fullSizeContentView]
        window.hasShadow = true
        
        updateManager = UpdateManager(presenterWindow: view.window)
        
    }
    
    override var representedObject: Any? {
        didSet {
            // Update the view, if already loaded.
        }
    }
    
    // MARK: - Setup
    private func setupActions() {
        if let view: NSButton = view.findView(withIdentifier: NSUserInterfaceItemIdentifier("Open")) {
            view.target = self
            view.action = #selector(open(_:))
        }
        
        if let popupButton = view.findView(withIdentifier: NSUserInterfaceItemIdentifier("Output format")) as? NSPopUpButton {
            popupButton.target = self
            popupButton.action = #selector(outputFormatSelect(_:))
        }
    }
    
    // MARK: - Interface Builder Actions
    @IBAction func checkForUpdates(_ sender: NSMenuItem) {
        updateManager.checkForAvailableUpdates()
    }
    
    @IBAction func selectGROB(_ sender: NSMenuItem) {
        G = sender.tag
        for item in dimgrobMenu.items {
            item.state = .off
        }
        sender.state = .on
        if let popupButton = view.findView(withIdentifier: NSUserInterfaceItemIdentifier("Output format")) as? NSPopUpButton {
            popupButton.selectItem(withTitle: "DIMGROB_P")
        }
    }
    
    // MARK: - Actions
    @objc private func outputFormatSelect(_ sender: NSPopUpButton) {
        if sender.title != "DIMGROB_P" {
            G = 0
            for item in dimgrobMenu.items {
                item.state = .off
            }
        }
    }
    
    @objc private func open(_ sender: NSButton) {
        guard !isOpenPanelPresented,
              let window = view.window else {
            return
        }
        
        let panel = NSOpenPanel()
        
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        
        isOpenPanelPresented = true
        
        panel.beginSheetModal(for: window) { [weak self] response in
            guard let self else { return }
            
            self.isOpenPanelPresented = false
            
            guard response == .OK else {
                return
            }
            
            let url = panel.url
            
            // Process selected file.
            if let url {
                Settings.shared.lastOpenedFile = url.path
                self.imageURL = url
                self.updateInfo()
            }
        }
    }
    
    @objc private func save(_ sender: NSButton) {
        guard !isOpenPanelPresented,
              let window = view.window else {
            return
        }
        
        guard let sourceURL = imageURL else {
            AlertPresenter.showInfo(
                on: view.window,
                title: "Image Unavailable",
                message: "No image is currently loaded. Please open an image before attempting to save it."
            )
            return
        }
        
        let panel = NSSavePanel()
        
        for type in Constants.DocumentExtensions.allowedSave {
            panel.allowedContentTypes.append(UTType(filenameExtension: type)!)
        }
        
        panel.nameFieldStringValue = "Untitled"
        panel.title = "Save Image"
        panel.directoryURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        
        isSavePanelPresented = true
        
        panel.beginSheetModal(for: window) { [weak self] response in
            guard let self else { return }
            
            self.isSavePanelPresented = false
            
            guard response == .OK else {
                return
            }
            
            let url = panel.url
            
            // Save file to url.
            if let destinationURL = url {
                
                let result = self.preprocessImage(at: sourceURL, to: destinationURL)
                
                if result.exitCode != 0 {
                    AlertPresenter.showInfo(
                        on: self.view.window,
                        title: "Image Processing Failed",
                        message: result.err ?? ""
                    )
                } else {
                    AlertPresenter.showInfo(
                        on: self.view.window,
                        title: "Image Saved",
                        message: "The image was successfully processed and saved to:\n\(destinationURL.lastPathComponent)"
                    )
                }
            }
        }
    }
    
    private func updateInfo() {
        guard let imageURL else { return }
        guard let nsImage = NSImage.init(contentsOf: imageURL) else { return }
        
        if let view: NSButton = view.findView(withIdentifier: NSUserInterfaceItemIdentifier("Save")) {
            view.target = self
            view.action = #selector(save(_:))
        }
        
        guard let cgImage = nsImage.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return }
        
        func setField(_ identifier: String, _ value: String) {
            if let field = view.findView(withIdentifier: NSUserInterfaceItemIdentifier(identifier)) as? NSTextField {
                field.stringValue = value
            }
        }
        
        setField("Width", "\(cgImage.width)")
        setField("Height", "\(cgImage.height)")
        setField("Color depth", "\(cgImage.bitsPerComponent)")
        setField("Color type", colourType(for: nsImage))
        setField("Input format", imageURL.pathExtension.uppercased())
        
        if let popupButton = view.findView(withIdentifier: NSUserInterfaceItemIdentifier("Output format")) as? NSPopUpButton {
            if let menu = popupButton.menu {
                if let item = menu.item(withTitle: "DIMGROB_P") {
                    item.isHidden = cgImage.bitsPerPixel < 16
                }
                
                if let item = menu.item(withTitle: "ICON") {
                    item.isHidden = !isPNG()
                }
            }
            
            popupButton.selectItem(withTitle: "GROB")
        }
        
        if let button = view.findView(withIdentifier: NSUserInterfaceItemIdentifier("Save")) as? NSButton {
            button.isEnabled = true
        }
    }
    
    private func isPNG() -> Bool {
        guard let url = imageURL else {
            return false
        }
        
        return url.pathExtension.lowercased() == "png"
    }
    
    private func colourType(for image: NSImage) -> String {
        
        guard let cgImage = image.cgImage(
            forProposedRect: nil,
            context: nil,
            hints: nil
        ) else {
            return "Unknown"
        }
        
        let hasAlpha: Bool
        
        switch cgImage.alphaInfo {
        case .none, .noneSkipFirst, .noneSkipLast:
            hasAlpha = false
        default:
            hasAlpha = true
        }
        
        switch cgImage.colorSpace?.model {
        case .monochrome:
            return hasAlpha ? "Greyscale + Alpha" : "Greyscale"
            
        case .rgb:
            return hasAlpha ? "RGBA" : "RGB"
            
        case .indexed:
            return "Indexed"
            
        default:
            return "Unknown"
        }
    }
    
    private func preprocessImage(
        at sourceURL: URL,
        to destinationURL: URL
    ) -> (out: String?, err: String?, exitCode: Int32) {
        
        let executableURL = Bundle.main.bundleURL
            .appending(path: "Contents/Resources")
            .appending(path: "grob")
        
        var arguments = [
            sourceURL.path,
            "-o",
            destinationURL.path,
            "-G\(G)"
        ]
        
        if let popupButton = view.findView(withIdentifier: NSUserInterfaceItemIdentifier("Output format")) as? NSPopUpButton {
            if popupButton.selectedItem?.title == "ICON" {
                arguments.append("--icon")
            }
        }
        
        
        // Remove any previous output to prevent stale results.
        try? FileManager.default.removeItem(at: destinationURL)
        
        return ProcessRunner.run(
            executable: executableURL,
            arguments: arguments
        )
    }
}

