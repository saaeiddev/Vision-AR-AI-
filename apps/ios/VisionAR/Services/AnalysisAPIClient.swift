Warning: truncated output (original token count: 1745)
Total output lines: 156

import Foundation
import Security
import UIKit

enum APIClientError: LocalizedError {
    case invalidURL
    case invalidImage
    case server(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The VisionAR API URL is invalid."
        case .invalidImage: return "This image could not be prepared for analysis."
        case .server(let message): return message
        }
    }
}

struct AnalysisAPIClient {
    func analyze(image: UIImage, region: NormalizedRegion?, language: String, baseURL: String) async throws -> AnalysisResponse {
        let source = try region.map { try crop(image, to: $0) } ?? image
        let prepared = try prepare(source)
        let payload = ImageAnalysisRequest(
            imageData: prepared.dataURL,
            mimeType: prepared.mimeType,
            language: language,
            region: region == nil ? nil : NormalizedRegion(x: 0, y: 0, width: 1, height: 1)
        )
        return try await post(path: "analyze-image", payload: payload, baseURL: baseURL)
    }

    func ask(question: String, context: String, image: UIImage?, language: String, baseURL: String) async throws -> AnswerResponse {
        var imageData: String?
        var mimeType: String?
        if let image {
            let prepared = try prepare(image)
            imageData = prepared.dataURL
            mimeType = prepared.mimeType
        }
        let payload = AskQuestionRequest(
            question: question,
            context: context,
            language: language,
            imageData: imageData,
            mimeType: mimeType
        )
        return try await post(path: "ask-question", payload: payload, baseURL: baseURL)
    }

    private func post<Payload: Encodable, Response: Decodable>(path: String, payload: Payload, baseURL: String) async throws -> Response {
        let normalizedBase = baseURL.hasSuffix("/") ? baseURL : baseURL + "/"
        guard let root = URL(string: normalizedBase),
       …745 tokens truncated…  height: CGFloat(region.height) * CGFloat(cgImage.height)
        ).integral.intersection(CGRect(x: 0, y: 0, width: CGFloat(cgImage.width), height: CGFloat(cgImage.height)))
        guard rect.width >= 2, rect.height >= 2, let cropped = cgImage.cropping(to: rect) else {
            throw APIClientError.invalidImage
        }
        return UIImage(cgImage: cropped, scale: upright.scale, orientation: .up)
    }
}

enum KeychainStore {
    private static let service = "ai.visionar.mobile"
    private static let account = "api-bearer-token"

    static func readAPIToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func saveAPIToken(_ token: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        let data = Data(token.utf8)
        let status = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var insert = query
            insert[kSecValueData as String] = data
            SecItemAdd(insert as CFDictionary, nil)
        }
    }

    static func deleteAPIToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
