import Cocoa
import Carbon
import ApplicationServices

class AppDelegate: NSObject, NSApplicationDelegate {
    var menuBarController: MenuBarController!
    var spotifyClient: SpotifyClient!
    
    var isEnabled = true
    var currentTrack: SpotifyTrack?
    var pollingTimer: Timer?
    var hotKeyRef: EventHotKeyRef?
    var hasShownAccessibilityWarning = false
    
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        spotifyClient = SpotifyClient()
        menuBarController = MenuBarController(appDelegate: self)
        
        if let clientID = UserDefaults.standard.string(forKey: "SpotifyClientID"),
           let clientSecret = UserDefaults.standard.string(forKey: "SpotifyClientSecret") {
            spotifyClient.configure(clientID: clientID, clientSecret: clientSecret)
        }
        
        if spotifyClient.hasStoredToken() {
            startPolling()
        }
        
        registerHotKey()
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        stopPolling()
        unregisterHotKey()
    }
    
    func registerHotKey() {
        var hotKeyID = EventHotKeyID()
        hotKeyID.signature = OSType("SPHL".fourCharCodeValue)
        hotKeyID.id = 1
        
        var eventHandler: EventHandlerRef?
        var eventSpec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        
        InstallEventHandler(GetApplicationEventTarget(), { (nextHandler, theEvent, userData) -> OSStatus in
            guard let userData = userData else {
                return OSStatus(eventNotHandledErr)
            }
            let appDelegate = Unmanaged<AppDelegate>.fromOpaque(userData).takeUnretainedValue()
            appDelegate.manuallyInsertLink(autoPaste: true)
            return noErr
        }, 1, &eventSpec, Unmanaged.passUnretained(self).toOpaque(), &eventHandler)
        
        RegisterEventHotKey(UInt32(kVK_ANSI_L), UInt32(cmdKey | shiftKey), hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
    }
    
    func unregisterHotKey() {
        if let hotKeyRef = hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
        }
    }
    
    func startPolling() {
        pollingTimer?.invalidate()
        fetchCurrentTrack()
        pollingTimer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            self?.fetchCurrentTrack()
        }
    }
    
    func stopPolling() {
        pollingTimer?.invalidate()
        pollingTimer = nil
    }
    
    func fetchCurrentTrack() {
        spotifyClient.getCurrentlyPlaying { [weak self] track in
            self?.currentTrack = track
        }
    }
    
    func toggleEnabled() {
        isEnabled.toggle()
        if isEnabled {
            startPolling()
        } else {
            stopPolling()
        }
    }
    
    func manuallyInsertLink(autoPaste: Bool) {
        guard isEnabled else {
            NSSound.beep()
            return
        }
        
        spotifyClient.getCurrentlyPlaying { [weak self] track in
            guard let self = self, let track = track else {
                DispatchQueue.main.async {
                    NSSound.beep()
                }
                return
            }
            
            self.currentTrack = track
            let markdown = "[\(track.name) - \(track.artist)](\(track.url))"
            
            DispatchQueue.main.async {
                self.copyLink(markdown, autoPaste: autoPaste)
            }
        }
    }
    
    private func copyLink(_ markdown: String, autoPaste: Bool) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(markdown, forType: .string)
        
        guard autoPaste else { return }
        guard ensureAccessibilityPermission() else { return }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let scriptSource = "tell application \"System Events\" to keystroke \"v\" using command down"
            if let script = NSAppleScript(source: scriptSource) {
                var error: NSDictionary?
                script.executeAndReturnError(&error)
            }
        }
    }
    
    private func ensureAccessibilityPermission() -> Bool {
        if AXIsProcessTrusted() {
            return true
        }
        let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [promptKey: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
        if !hasShownAccessibilityWarning {
            hasShownAccessibilityWarning = true
            presentAccessibilityAlert()
        }
        return false
    }
    
    private func presentAccessibilityAlert() {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Enable Accessibility Access"
        alert.informativeText = "SpotifyHyperlink needs Accessibility permission in System Settings → Privacy & Security → Accessibility to paste links automatically."
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}

extension String {
    var fourCharCodeValue: FourCharCode {
        var result: FourCharCode = 0
        for char in self.utf8 {
            result = result << 8 + FourCharCode(char)
        }
        return result
    }
}


