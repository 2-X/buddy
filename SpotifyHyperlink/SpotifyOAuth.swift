import Foundation
import Security
import Cocoa

class SpotifyOAuth {
    private let clientID: String
    private let clientSecret: String
    private let redirectURI = "http://127.0.0.1:8888/callback"
    private let scopes = ["user-read-currently-playing", "user-read-playback-state"]
    
    private let keychainServiceAccess = "com.spotifyhyperlink.accesstoken"
    private let keychainServiceRefresh = "com.spotifyhyperlink.refreshtoken"
    
    private var localServer: LocalCallbackServer?
    
    init(clientID: String, clientSecret: String) {
        self.clientID = clientID
        self.clientSecret = clientSecret
    }
    
    func authorize(completion: @escaping (Bool) -> Void) {
        localServer = LocalCallbackServer()
        
        localServer?.start { [weak self] code in
            guard let self = self, let code = code else {
                completion(false)
                return
            }
            
            self.exchangeCodeForToken(code: code, completion: completion)
        }
        
        guard let authURL = buildAuthorizationURL() else {
            completion(false)
            return
        }
        
        NSWorkspace.shared.open(authURL)
    }
    
    private func buildAuthorizationURL() -> URL? {
        var components = URLComponents(string: "https://accounts.spotify.com/authorize")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "scope", value: scopes.joined(separator: " ")),
            URLQueryItem(name: "show_dialog", value: "true")
        ]
        return components?.url
    }
    
    private func exchangeCodeForToken(code: String, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: "https://accounts.spotify.com/api/token") else {
            completion(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let credentials = "\(clientID):\(clientSecret)".data(using: .utf8)!.base64EncodedString()
        request.setValue("Basic \(credentials)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyParams = [
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": redirectURI
        ]
        
        request.httpBody = bodyParams.map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
            .data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self,
                  let data = data,
                  error == nil,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let accessToken = json["access_token"] as? String,
                  let refreshToken = json["refresh_token"] as? String else {
                completion(false)
                return
            }
            
            self.saveToken(accessToken, service: self.keychainServiceAccess)
            self.saveToken(refreshToken, service: self.keychainServiceRefresh)
            
            DispatchQueue.main.async {
                completion(true)
            }
        }.resume()
    }
    
    func refreshAccessToken(completion: @escaping (String?) -> Void) {
        guard let refreshToken = loadToken(service: keychainServiceRefresh),
              let url = URL(string: "https://accounts.spotify.com/api/token") else {
            completion(nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let credentials = "\(clientID):\(clientSecret)".data(using: .utf8)!.base64EncodedString()
        request.setValue("Basic \(credentials)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyParams = [
            "grant_type": "refresh_token",
            "refresh_token": refreshToken
        ]
        
        request.httpBody = bodyParams.map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
            .data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self,
                  let data = data,
                  error == nil,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let accessToken = json["access_token"] as? String else {
                completion(nil)
                return
            }
            
            self.saveToken(accessToken, service: self.keychainServiceAccess)
            
            DispatchQueue.main.async {
                completion(accessToken)
            }
        }.resume()
    }
    
    func getAccessToken() -> String? {
        return loadToken(service: keychainServiceAccess)
    }
    
    func hasRefreshToken() -> Bool {
        return loadToken(service: keychainServiceRefresh) != nil
    }
    
    func clearTokens() {
        deleteToken(service: keychainServiceAccess)
        deleteToken(service: keychainServiceRefresh)
    }
    
    private func saveToken(_ token: String, service: String) {
        deleteToken(service: service)
        
        let data = token.data(using: .utf8)!
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
            kSecValueData as String: data
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        if status != errSecSuccess {
            NSLog("Failed to save token for \(service): \(status)")
        }
    }
    
    private func loadToken(service: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess,
           let data = result as? Data,
           let token = String(data: data, encoding: .utf8) {
            return token
        }
        return nil
    }
    
    private func deleteToken(service: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        
        SecItemDelete(query as CFDictionary)
    }
}

class LocalCallbackServer {
    private var server: CFSocket?
    private var completion: ((String?) -> Void)?
    
    func start(completion: @escaping (String?) -> Void) {
        self.completion = completion
        
        var context = CFSocketContext(version: 0, info: Unmanaged.passUnretained(self).toOpaque(), retain: nil, release: nil, copyDescription: nil)
        
        server = CFSocketCreate(
            kCFAllocatorDefault,
            PF_INET,
            SOCK_STREAM,
            IPPROTO_TCP,
            CFSocketCallBackType.acceptCallBack.rawValue,
            { socket, callbackType, address, data, info in
                guard let info = info else { return }
                let server = Unmanaged<LocalCallbackServer>.fromOpaque(info).takeUnretainedValue()
                server.handleConnection(socket: socket, data: data)
            },
            &context
        )
        
        var addr = sockaddr_in()
        addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = (8888 as in_port_t).bigEndian
        addr.sin_addr.s_addr = INADDR_ANY.bigEndian
        
        let data = Data(bytes: &addr, count: MemoryLayout<sockaddr_in>.size)
        
        guard CFSocketSetAddress(server, data as CFData) == .success else {
            stop()
            return
        }
        
        let runLoopSource = CFSocketCreateRunLoopSource(kCFAllocatorDefault, server, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
    }
    
    private func handleConnection(socket: CFSocket?, data: UnsafeRawPointer?) {
        guard let data = data else { return }
        
        let nativeSocket = data.load(as: CFSocketNativeHandle.self)
        
        DispatchQueue.global().async { [weak self] in
            var buffer = [UInt8](repeating: 0, count: 4096)
            let bytesRead = recv(nativeSocket, &buffer, buffer.count, 0)
            
            if bytesRead > 0 {
                let request = String(bytes: buffer[..<bytesRead], encoding: .utf8) ?? ""
                
                let code = self?.extractCode(from: request)
                let body: String
                if code != nil {
                    body = "<html><body><h1>Success!</h1><p>You can close this window and return to the app.</p><script>window.close();</script></body></html>"
                } else {
                    body = "<html><body><h1>Waiting...</h1><p>Could not detect Spotify authorization code. Please return to the app.</p></body></html>"
                }
                let response = """
                HTTP/1.1 200 OK\r
                Content-Type: text/html; charset=utf-8\r
                Content-Length: \(body.utf8.count)\r
                Connection: close\r
                \r
                \(body)
                """
                
                response.utf8CString.withUnsafeBytes { bytes in
                    _ = send(nativeSocket, bytes.baseAddress, bytes.count - 1, 0)
                }
                
                if let code = code {
                    DispatchQueue.main.async {
                        self?.completion?(code)
                        self?.stop()
                    }
                }
            }
            
            close(nativeSocket)
        }
    }
    
    private func extractCode(from request: String) -> String? {
        guard let firstLine = request.components(separatedBy: "\r\n").first else {
            return nil
        }
        let parts = firstLine.split(separator: " ")
        guard parts.count >= 2 else { return nil }
        let path = String(parts[1])
        guard let components = URLComponents(string: "http://127.0.0.1\(path)"),
              let items = components.queryItems else { return nil }
        return items.first(where: { $0.name == "code" })?.value
    }
    
    func stop() {
        if let server = server {
            CFSocketInvalidate(server)
            self.server = nil
        }
        completion = nil
    }
}

