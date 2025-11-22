//
//  StockDataService.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

class StockDataService {
    static let shared = StockDataService()
    private let apiService = APIService.shared

    private init() {}

    // Fetch stock quote from Finnhub
    func fetchStockQuote(ticker: String) async throws -> Stock {
        guard var urlComponents = URLComponents(string: "\(APIEndpoints.finnhubBase)\(APIEndpoints.finnhubQuote)") else {
            throw APIError.invalidURL
        }

        urlComponents.queryItems = [
            URLQueryItem(name: "symbol", value: ticker),
            URLQueryItem(name: "token", value: APIKeys.finnhub)
        ]

        guard let url = urlComponents.url else {
            throw APIError.invalidURL
        }

        struct FinnhubQuote: Codable {
            let c: Double  // Current price
            let h: Double  // High
            let l: Double  // Low
            let o: Double  // Open
            let pc: Double // Previous close
            let t: Int64   // Timestamp
        }

        let quote: FinnhubQuote = try await apiService.get(url: url)

        let change = quote.c - quote.pc
        let changePercent = (change / quote.pc) * 100

        return Stock(
            ticker: ticker,
            currentPrice: quote.c,
            previousClose: quote.pc,
            change: change,
            changePercent: changePercent,
            lastUpdated: Date(timeIntervalSince1970: TimeInterval(quote.t))
        )
    }

    // Fetch multiple stock quotes
    func fetchMultipleQuotes(tickers: [String]) async throws -> [Stock] {
        try await withThrowingTaskGroup(of: Stock.self) { group in
            for ticker in tickers {
                group.addTask {
                    try await self.fetchStockQuote(ticker: ticker)
                }
            }

            var stocks: [Stock] = []
            for try await stock in group {
                stocks.append(stock)
            }
            return stocks
        }
    }

    // Search for stocks
    func searchStocks(query: String) async throws -> [Stock] {
        // Mock data for demo - in production, use a real search API
        let commonStocks = [
            ("AAPL", "Apple Inc.", 175.0),
            ("GOOGL", "Alphabet Inc.", 140.0),
            ("MSFT", "Microsoft Corp.", 380.0),
            ("TSLA", "Tesla Inc.", 245.0),
            ("AMZN", "Amazon.com Inc.", 155.0),
            ("NVDA", "NVIDIA Corp.", 495.0),
            ("META", "Meta Platforms", 485.0),
            ("BRK.B", "Berkshire Hathaway", 365.0),
            ("JPM", "JPMorgan Chase", 155.0),
            ("V", "Visa Inc.", 265.0)
        ]

        let filtered = commonStocks.filter {
            $0.0.lowercased().contains(query.lowercased()) ||
            $0.1.lowercased().contains(query.lowercased())
        }

        return filtered.map { ticker, name, price in
            Stock(
                ticker: ticker,
                name: name,
                currentPrice: price,
                previousClose: price * 0.99,
                change: price * 0.01,
                changePercent: 1.0
            )
        }
    }

    // Get market summary
    func getMarketSummary() async throws -> [Stock] {
        let majorIndices = ["SPY", "QQQ", "DIA", "IWM"]
        return try await fetchMultipleQuotes(tickers: majorIndices)
    }
}
