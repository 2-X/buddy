import Cocoa

class CredentialIDField: NSTextField {
    weak var secretField: NSSecureTextField?
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.type == .keyDown,
           event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command,
           event.charactersIgnoringModifiers?.lowercased() == "v" {
            if handleClipboardPaste() {
                return true
            }
        }
        return super.performKeyEquivalent(with: event)
    }
    private func handleClipboardPaste() -> Bool {
        guard let raw = NSPasteboard.general.string(forType: .string) else { return false }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let separators: [Character] = [":", "\n", "\t"]
        var parts: [String] = []
        for separator in separators {
            if trimmed.contains(separator) {
                parts = trimmed.split(separator: separator, maxSplits: 2, omittingEmptySubsequences: false).map { String($0) }
                break
            }
        }
        if parts.isEmpty {
            parts = [trimmed]
        }
        guard parts.count >= 2 else { return false }
        stringValue = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
        secretField?.stringValue = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
        currentEditor()?.selectedRange = NSRange(location: stringValue.count, length: 0)
        return true
    }
}

class SettingsWindow: NSWindowController, NSWindowDelegate {
    private weak var appDelegate: AppDelegate?
    private var clientIDTextField: CredentialIDField!
    private var clientSecretTextField: NSSecureTextField!
    private var loginButton: NSButton!
    private var logoutButton: NSButton!
    private var statusLabel: NSTextField!
    
    init(appDelegate: AppDelegate) {
        self.appDelegate = appDelegate
        
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 350),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "Spotify Hyperlink Settings"
        window.center()
        
        super.init(window: window)
        
        window.delegate = self
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        guard let contentView = window?.contentView else { return }
        
        let titleLabel = NSTextField(labelWithString: "Spotify App Credentials")
        titleLabel.font = NSFont.boldSystemFont(ofSize: 14)
        titleLabel.frame = NSRect(x: 20, y: 290, width: 460, height: 20)
        contentView.addSubview(titleLabel)
        
        let infoLabel = NSTextField(labelWithString: "Create a Spotify app at: https://developer.spotify.com/dashboard\nSet redirect URI to: http://127.0.0.1:8888/callback")
        infoLabel.font = NSFont.systemFont(ofSize: 11)
        infoLabel.textColor = .secondaryLabelColor
        infoLabel.frame = NSRect(x: 20, y: 250, width: 460, height: 35)
        infoLabel.maximumNumberOfLines = 3
        contentView.addSubview(infoLabel)
        
        let clientIDLabel = NSTextField(labelWithString: "Client ID:")
        clientIDLabel.font = NSFont.systemFont(ofSize: 12)
        clientIDLabel.frame = NSRect(x: 20, y: 218, width: 100, height: 20)
        clientIDLabel.alignment = .right
        contentView.addSubview(clientIDLabel)
        
        clientIDTextField = CredentialIDField(frame: NSRect(x: 130, y: 215, width: 350, height: 24))
        clientIDTextField.placeholderString = "Your Spotify Client ID"
        if let savedClientID = UserDefaults.standard.string(forKey: "SpotifyClientID") {
            clientIDTextField.stringValue = savedClientID
        }
        contentView.addSubview(clientIDTextField)
        
        let clientSecretLabel = NSTextField(labelWithString: "Client Secret:")
        clientSecretLabel.font = NSFont.systemFont(ofSize: 12)
        clientSecretLabel.frame = NSRect(x: 20, y: 188, width: 100, height: 20)
        clientSecretLabel.alignment = .right
        contentView.addSubview(clientSecretLabel)
        
        clientSecretTextField = NSSecureTextField(frame: NSRect(x: 130, y: 185, width: 350, height: 24))
        clientSecretTextField.placeholderString = "Your Spotify Client Secret"
        if let savedClientSecret = UserDefaults.standard.string(forKey: "SpotifyClientSecret") {
            clientSecretTextField.stringValue = savedClientSecret
        }
        contentView.addSubview(clientSecretTextField)
        
        clientIDTextField.secretField = clientSecretTextField
        
        loginButton = NSButton(frame: NSRect(x: 380, y: 145, width: 100, height: 32))
        loginButton.title = "Login"
        loginButton.bezelStyle = .rounded
        loginButton.target = self
        loginButton.action = #selector(loginWithSpotify)
        contentView.addSubview(loginButton)
        
        logoutButton = NSButton(frame: NSRect(x: 270, y: 145, width: 100, height: 32))
        logoutButton.title = "Logout"
        logoutButton.bezelStyle = .rounded
        logoutButton.target = self
        logoutButton.action = #selector(logout)
        contentView.addSubview(logoutButton)
        
        statusLabel = NSTextField(labelWithString: "")
        statusLabel.font = NSFont.systemFont(ofSize: 12)
        statusLabel.textColor = .secondaryLabelColor
        statusLabel.frame = NSRect(x: 20, y: 110, width: 460, height: 30)
        statusLabel.maximumNumberOfLines = 2
        contentView.addSubview(statusLabel)
        
        let hotkeyLabel = NSTextField(labelWithString: "Press ⌘⇧L to insert current Spotify track as a link")
        hotkeyLabel.font = NSFont.systemFont(ofSize: 12)
        hotkeyLabel.textColor = .secondaryLabelColor
        hotkeyLabel.frame = NSRect(x: 20, y: 70, width: 460, height: 40)
        hotkeyLabel.maximumNumberOfLines = 2
        contentView.addSubview(hotkeyLabel)
        
        updateStatus()
    }
    
    @objc private func loginWithSpotify() {
        let clientID = clientIDTextField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let clientSecret = clientSecretTextField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !clientID.isEmpty, !clientSecret.isEmpty else {
            statusLabel.stringValue = "Please enter both Client ID and Client Secret"
            statusLabel.textColor = .systemRed
            return
        }
        
        UserDefaults.standard.set(clientID, forKey: "SpotifyClientID")
        UserDefaults.standard.set(clientSecret, forKey: "SpotifyClientSecret")
        
        appDelegate?.spotifyClient.configure(clientID: clientID, clientSecret: clientSecret)
        
        statusLabel.stringValue = "Opening browser for authorization..."
        statusLabel.textColor = .systemBlue
        loginButton.isEnabled = false
        
        appDelegate?.spotifyClient.oauth?.authorize { [weak self] success in
            DispatchQueue.main.async {
                self?.loginButton.isEnabled = true
                if success {
                    self?.statusLabel.stringValue = "✓ Successfully logged in!"
                    self?.statusLabel.textColor = .systemGreen
                    self?.appDelegate?.startPolling()
                    self?.updateStatus()
                } else {
                    self?.statusLabel.stringValue = "Login failed. Please try again."
                    self?.statusLabel.textColor = .systemRed
                }
            }
        }
    }
    
    @objc private func logout() {
        appDelegate?.spotifyClient.clearToken()
        appDelegate?.stopPolling()
        
        statusLabel.stringValue = "Logged out successfully"
        statusLabel.textColor = .systemOrange
        updateStatus()
    }
    
    private func updateStatus() {
        if let hasToken = appDelegate?.spotifyClient.hasStoredToken(), hasToken {
            statusLabel.stringValue = "✓ Logged in with Spotify\nTokens will refresh automatically"
            statusLabel.textColor = .systemGreen
            clientIDTextField.isEnabled = false
            clientSecretTextField.isEnabled = false
            loginButton.isEnabled = false
            logoutButton.isEnabled = true
        } else {
            statusLabel.stringValue = "Not logged in. Enter credentials and click Login."
            statusLabel.textColor = .systemOrange
            clientIDTextField.isEnabled = true
            clientSecretTextField.isEnabled = true
            loginButton.isEnabled = true
            logoutButton.isEnabled = false
        }
    }
    
    override func showWindow(_ sender: Any?) {
        super.showWindow(sender)
        updateStatus()
    }
}

