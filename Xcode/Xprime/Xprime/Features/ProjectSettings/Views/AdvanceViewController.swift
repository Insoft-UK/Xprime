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

import Cocoa

final class AdvanceViewController: NSViewController, NSTextFieldDelegate, NSComboBoxDelegate {
    @IBOutlet weak var fallback: NSButton!
    @IBOutlet weak var minification: NSButton!
    
    private var projectManager: ProjectManager?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    override func viewDidAppear() {
        super.viewDidAppear()
        
        guard let window = view.window, let mainVC = presentingViewController as? MainViewController else { return }
        window.center()
        window.isMovableByWindowBackground = false
        window.titleVisibility = .hidden
//        window.titlebarAppearsTransparent = true
        window.styleMask = [.titled]

    }
    

    private func setup() {

        
        configureFallbackSelection()
        configureFallbackActions()
        
        configureMinificationSelection()
        configureMinificationActions()
    }
    
    // MARK: - Actions
    
    
    @objc private func minificationSwitchToggled(_ sender: NSSwitch) {
        if sender.state == .on {
            ProjectSettings.shared.minification = true
        } else {
            ProjectSettings.shared.minification = false
        }
    }
    
    @objc private func fallbackSwitchToggled(_ sender: NSSwitch) {
        ProjectSettings.shared.plainFallbackText = sender.state == .on
    }
    

    @IBAction func close(_ sender: Any) {
        self.view.window?.close()
    }
    
    // MARK: - Private Helpers
    private func configureFallbackSelection() {
        self.fallback.state = ProjectSettings.shared.plainFallbackText ? .on : .off
    }
    
    private func configureFallbackActions() {
        fallback.target = self
        fallback.action = #selector(fallbackSwitchToggled(_:))
    }
    
    private func configureMinificationSelection() {
        self.minification.state = ProjectSettings.shared.minification ? .on : .off
    }
    
    private func configureMinificationActions() {
        minification.target = self
        minification.action = #selector(minificationSwitchToggled)
    }
}
