//
//  APIService.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case invalidResponse
    case decodingError(Error)
    case rateLimitExceeded
    case unauthorized
    case serverError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .rateLimitExceeded:
            return "API rate limit exceeded. Please try again later."
        case .unauthorized:
            return "Unauthorized access"
        case .serverError(let code):
            return "Server error with code: \(code)"
        }
    }
}

class APIService {
    static let shared = APIService()
    private let session: URLSession
    private let cache = NSCache<NSString, CachedResponse>()

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }

    func request<T: Decodable>(
        url: URL,
        method: String = "GET",
        headers: [String: String]? = nil,
        body: Data? = nil,
        cachePolicy: CachePolicy = .default
    ) async throws -> T {
        // Check cache first
        if cachePolicy == .cacheFirst,
           let cached = cache.object(forKey: url.absoluteString as NSString),
           !cached.isExpired {
            if let data = cached.data as? T {
                return data
            }
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = body

        // Set default headers
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Add custom headers
        headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            do {
                let decoded = try JSONDecoder().decode(T.self, from: data)

                // Cache the response
                if cachePolicy != .noCache {
                    let cached = CachedResponse(data: decoded, expiresAt: Date().addingTimeInterval(300))
                    cache.setObject(cached, forKey: url.absoluteString as NSString)
                }

                return decoded
            } catch {
                throw APIError.decodingError(error)
            }
        case 401:
            throw APIError.unauthorized
        case 429:
            throw APIError.rateLimitExceeded
        case 400...499:
            throw APIError.invalidResponse
        case 500...599:
            throw APIError.serverError(httpResponse.statusCode)
        default:
            throw APIError.invalidResponse
        }
    }

    func get<T: Decodable>(
        url: URL,
        headers: [String: String]? = nil,
        cachePolicy: CachePolicy = .default
    ) async throws -> T {
        try await request(url: url, method: "GET", headers: headers, cachePolicy: cachePolicy)
    }

    func post<T: Decodable>(
        url: URL,
        headers: [String: String]? = nil,
        body: Data? = nil
    ) async throws -> T {
        try await request(url: url, method: "POST", headers: headers, body: body, cachePolicy: .noCache)
    }
}

enum CachePolicy {
    case `default`
    case cacheFirst
    case noCache
}

class CachedResponse {
    let data: Any
    let expiresAt: Date

    init(data: Any, expiresAt: Date) {
        self.data = data
        self.expiresAt = expiresAt
    }

    var isExpired: Bool {
        Date() > expiresAt
    }
}
