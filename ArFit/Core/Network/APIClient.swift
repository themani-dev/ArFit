import Foundation
import FirebaseAuth

// MARK: - Error

enum APIError: LocalizedError {
    case badURL
    case noUser
    case http(Int, String?)
    case decode(Error)

    var errorDescription: String? {
        switch self {
        case .badURL:             return "Invalid request URL."
        case .noUser:             return "No authenticated user."
        case .http(let c, let m): return m ?? "Server error (\(c))."
        case .decode:             return "Unexpected server response."
        }
    }
}

// MARK: - Client

final class APIClient {
    static let shared = APIClient()

    private let base: String
    private let session: URLSession
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    private init(base: String = AppConfig.backendBaseURL) {
        self.base = base
        self.session = .shared
    }

    // Unauthenticated POST
    func post<Req: Encodable, Res: Decodable>(_ path: String, body: Req) async throws -> Res {
        try await send("POST", path: path, body: body, token: nil)
    }

    // Authenticated GET
    func authGet<Res: Decodable>(_ path: String) async throws -> Res {
        let token = try await idToken()
        return try await send("GET", path: path, body: Optional<EmptyBody>.none, token: token)
    }

    // Authenticated PATCH
    func authPatch<Req: Encodable, Res: Decodable>(_ path: String, body: Req) async throws -> Res {
        let token = try await idToken()
        return try await send("PATCH", path: path, body: body, token: token)
    }

    // Authenticated multipart image upload — POST with JPEG body, decodes JSON response
    func uploadImageData<Res: Decodable>(_ path: String, imageData: Data) async throws -> Res {
        let token = try await idToken()
        guard let url = URL(string: base + path) else { throw APIError.badURL }
        let boundary = "Boundary-\(UUID().uuidString)"
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"avatar.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        req.httpBody = body
        let (data, response) = try await session.data(for: req)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard 200..<300 ~= code else {
            let detail = (try? decoder.decode(ErrorEnvelope.self, from: data))?.detail
            throw APIError.http(code, detail)
        }
        return try decoder.decode(Res.self, from: data)
    }

    // Authenticated DELETE (no response body — expects 204)
    func authDelete(_ path: String) async throws {
        let token = try await idToken()
        guard let url = URL(string: base + path) else { throw APIError.badURL }
        var req = URLRequest(url: url)
        req.httpMethod = "DELETE"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (_, response) = try await session.data(for: req)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard 200..<300 ~= code else { throw APIError.http(code, nil) }
    }

    // MARK: - Private

    private func send<Req: Encodable, Res: Decodable>(
        _ method: String,
        path: String,
        body: Req?,
        token: String?
    ) async throws -> Res {
        guard let url = URL(string: base + path) else { throw APIError.badURL }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token { req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        if let body { req.httpBody = try encoder.encode(body) }

        let (data, response) = try await session.data(for: req)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0

        guard 200..<300 ~= code else {
            let detail = (try? decoder.decode(ErrorEnvelope.self, from: data))?.detail
            throw APIError.http(code, detail)
        }
        do {
            return try decoder.decode(Res.self, from: data)
        } catch {
            throw APIError.decode(error)
        }
    }

    private func idToken() async throws -> String {
        guard let user = Auth.auth().currentUser else { throw APIError.noUser }
        return try await user.getIDToken()
    }
}

private struct EmptyBody: Encodable {}
private struct ErrorEnvelope: Decodable { let detail: String? }
