import Cocoa

class MenuBarController {
    private var statusItem: NSStatusItem!
    private weak var appDelegate: AppDelegate?
    private var settingsWindow: SettingsWindow?
    
    init(appDelegate: AppDelegate) {
        self.appDelegate = appDelegate
        setupMenuBar()
    }
    
    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            if let image = NSImage(systemSymbolName: "music.note", accessibilityDescription: "Spotify Hyperlink") {
                image.isTemplate = true
                button.image = image
            } else {
                button.title = "♫"
                button.font = NSFont.systemFont(ofSize: NSFont.systemFontSize)
            }
            button.toolTip = "Spotify Hyperlink"
        }
        
        statusItem.isVisible = true
        
        setupMenu()
    }
    
    private func setupMenu() {
        let menu = NSMenu()
        
        let currentTrackItem = NSMenuItem(title: "No track playing", action: nil, keyEquivalent: "")
        currentTrackItem.tag = 999
        menu.addItem(currentTrackItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let enabledItem = NSMenuItem(title: "Enabled", action: #selector(toggleEnabled), keyEquivalent: "")
        enabledItem.target = self
        enabledItem.state = .on
        enabledItem.tag = 100
        menu.addItem(enabledItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let insertLinkItem = NSMenuItem(title: "Insert Link (⌘⇧L)", action: #selector(insertLink), keyEquivalent: "l")
        insertLinkItem.keyEquivalentModifierMask = [.command, .shift]
        insertLinkItem.target = self
        menu.addItem(insertLinkItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let settingsItem = NSMenuItem(title: "Settings...", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusItem.menu = menu
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateCurrentTrackDisplay()
        }
    }
    
    private func updateCurrentTrackDisplay() {
        guard let menu = statusItem.menu,
              let item = menu.item(withTag: 999) else { return }
        
        if let track = appDelegate?.currentTrack {
            item.title = "\(track.name) - \(track.artist)"
        } else {
            item.title = "No track playing"
        }
    }
    
    @objc private func toggleEnabled() {
        appDelegate?.toggleEnabled()
        
        if let menu = statusItem.menu,
           let item = menu.item(withTag: 100) {
            item.state = (appDelegate?.isEnabled ?? false) ? .on : .off
            item.title = (appDelegate?.isEnabled ?? false) ? "Enabled" : "Disabled"
        }
    }
    
    @objc private func insertLink() {
        appDelegate?.manuallyInsertLink(autoPaste: false)
    }
    
    @objc func openSettings() {
        if settingsWindow == nil {
            settingsWindow = SettingsWindow(appDelegate: appDelegate!)
        }
        settingsWindow?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }
}

