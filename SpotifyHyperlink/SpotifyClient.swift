import Foundation

struct SpotifyTrack {
    let name: String
    let artist: String
    let album: String
    let url: String
}

class SpotifyClient {
    private let baseURL = "https://api.spotify.com/v1"
    var oauth: SpotifyOAuth?
    
    init() {
    }
    
    func configure(clientID: String, clientSecret: String) {
        oauth = SpotifyOAuth(clientID: clientID, clientSecret: clientSecret)
    }
    
    func hasStoredToken() -> Bool {
        return oauth?.hasRefreshToken() ?? false
    }
    
    func clearToken() {
        oauth?.clearTokens()
    }
    
    func getCurrentlyPlaying(completion: @escaping (SpotifyTrack?) -> Void) {
        guard let oauth = oauth else {
            completion(nil)
            return
        }
        
        makeRequest(oauth: oauth, attempt: 1, completion: completion)
    }
    
    private func makeRequest(oauth: SpotifyOAuth, attempt: Int, completion: @escaping (SpotifyTrack?) -> Void) {
        guard let token = oauth.getAccessToken() else {
            if attempt == 1 {
                oauth.refreshAccessToken { [weak self] newToken in
                    if newToken != nil {
                        self?.makeRequest(oauth: oauth, attempt: 2, completion: completion)
                    } else {
                        completion(nil)
                    }
                }
            } else {
                completion(nil)
            }
            return
        }
        
        let url = URL(string: "\(baseURL)/me/player/currently-playing")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401, attempt == 1 {
                oauth.refreshAccessToken { newToken in
                    if newToken != nil {
                        self?.makeRequest(oauth: oauth, attempt: 2, completion: completion)
                    } else {
                        completion(nil)
                    }
                }
                return
            }
            
            guard let data = data,
                  error == nil,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let item = json["item"] as? [String: Any],
                  let name = item["name"] as? String,
                  let artists = item["artists"] as? [[String: Any]],
                  let firstArtist = artists.first,
                  let artistName = firstArtist["name"] as? String,
                  let album = item["album"] as? [String: Any],
                  let albumName = album["name"] as? String,
                  let externalUrls = item["external_urls"] as? [String: Any],
                  let spotifyUrl = externalUrls["spotify"] as? String else {
                completion(nil)
                return
            }
            
            let track = SpotifyTrack(
                name: name,
                artist: artistName,
                album: albumName,
                url: spotifyUrl
            )
            
            DispatchQueue.main.async {
                completion(track)
            }
        }.resume()
    }
}

