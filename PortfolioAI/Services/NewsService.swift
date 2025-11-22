//
//  NewsService.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

class NewsService {
    static let shared = NewsService()
    private let apiService = APIService.shared

    private init() {}

    // Fetch news from Finnhub
    func fetchNews(ticker: String? = nil, from: Date? = nil, to: Date? = nil) async throws -> [NewsArticle] {
        guard var urlComponents = URLComponents(string: "\(APIEndpoints.finnhubBase)\(APIEndpoints.finnhubNews)") else {
            throw APIError.invalidURL
        }

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        var queryItems = [
            URLQueryItem(name: "token", value: APIKeys.finnhub)
        ]

        if let ticker = ticker {
            queryItems.append(URLQueryItem(name: "symbol", value: ticker))
        }

        if let from = from {
            queryItems.append(URLQueryItem(name: "from", value: dateFormatter.string(from: from)))
        }

        if let to = to {
            queryItems.append(URLQueryItem(name: "to", value: dateFormatter.string(from: to)))
        }

        urlComponents.queryItems = queryItems

        guard let url = urlComponents.url else {
            throw APIError.invalidURL
        }

        struct FinnhubNews: Codable {
            let category: String
            let datetime: Int64
            let headline: String
            let id: Int
            let image: String
            let related: String
            let source: String
            let summary: String
            let url: String
        }

        let newsItems: [FinnhubNews] = try await apiService.get(url: url, cachePolicy: .cacheFirst)

        return newsItems.map { item in
            NewsArticle(
                title: item.headline,
                source: item.source,
                url: item.url,
                publishedAt: Date(timeIntervalSince1970: TimeInterval(item.datetime)),
                content: item.summary,
                sentiment: .neutral,
                mentionedTickers: item.related.components(separatedBy: ","),
                category: item.category,
                imageUrl: item.image.isEmpty ? nil : item.image
            )
        }
    }

    // Fetch general market news
    func fetchMarketNews() async throws -> [NewsArticle] {
        // Mock data for demo purposes
        let mockNews = [
            NewsArticle(
                title: "Federal Reserve Holds Interest Rates Steady",
                source: "Financial Times",
                url: "https://example.com/news1",
                publishedAt: Date().addingTimeInterval(-3600),
                content: "The Federal Reserve decided to maintain current interest rates amid economic uncertainty.",
                aiSummary: "Fed holds rates steady. Market responds positively.",
                sentiment: .neutral,
                mentionedTickers: ["SPY", "QQQ"],
                relevanceScore: 0.9,
                category: "Economy"
            ),
            NewsArticle(
                title: "Tech Stocks Rally on Strong Earnings",
                source: "Bloomberg",
                url: "https://example.com/news2",
                publishedAt: Date().addingTimeInterval(-7200),
                content: "Major technology companies reported better-than-expected earnings, driving market gains.",
                aiSummary: "Tech earnings beat expectations. AAPL, MSFT, GOOGL up.",
                sentiment: .bullish,
                mentionedTickers: ["AAPL", "MSFT", "GOOGL"],
                relevanceScore: 0.85,
                category: "Technology"
            ),
            NewsArticle(
                title: "Oil Prices Drop on Supply Concerns",
                source: "Reuters",
                url: "https://example.com/news3",
                publishedAt: Date().addingTimeInterval(-10800),
                content: "Crude oil prices fell sharply as supply concerns ease in global markets.",
                aiSummary: "Oil down 3% on oversupply concerns. Energy stocks affected.",
                sentiment: .bearish,
                mentionedTickers: ["XOM", "CVX"],
                relevanceScore: 0.75,
                category: "Energy"
            )
        ]

        return mockNews
    }

    // Fetch news for specific tickers
    func fetchNewsForTickers(_ tickers: [String]) async throws -> [NewsArticle] {
        var allNews: [NewsArticle] = []

        for ticker in tickers {
            do {
                let news = try await fetchNews(ticker: ticker)
                allNews.append(contentsOf: news)
            } catch {
                print("Error fetching news for \(ticker): \(error)")
            }
        }

        // Remove duplicates and sort by date
        let uniqueNews = Array(Set(allNews)).sorted { $0.publishedAt > $1.publishedAt }
        return uniqueNews
    }

    // Fetch personalized news feed based on portfolio and watchlist
    func fetchPersonalizedNews(portfolio: Portfolio, watchlist: [WatchlistItem]) async throws -> [NewsArticle] {
        var tickers = Set<String>()

        // Add portfolio holdings
        portfolio.holdings.forEach { tickers.insert($0.ticker) }

        // Add watchlist items
        watchlist.forEach { tickers.insert($0.ticker) }

        return try await fetchNewsForTickers(Array(tickers))
    }
}
