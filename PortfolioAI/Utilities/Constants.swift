//
//  Constants.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

struct APIKeys {
    // Replace these with your actual API keys
    static let polygonIO = "YOUR_POLYGON_API_KEY"
    static let finnhub = "YOUR_FINNHUB_API_KEY"
    static let alphaVantage = "YOUR_ALPHA_VANTAGE_API_KEY"
    static let newsAPI = "YOUR_NEWS_API_KEY"
    static let anthropicClaude = "YOUR_ANTHROPIC_API_KEY"
}

struct APIEndpoints {
    // Polygon.io
    static let polygonBase = "https://api.polygon.io"
    static let polygonStockPrice = "/v2/aggs/ticker/{ticker}/prev"
    static let polygonQuote = "/v2/last/trade/{ticker}"

    // Finnhub
    static let finnhubBase = "https://finnhub.io/api/v1"
    static let finnhubQuote = "/quote"
    static let finnhubNews = "/company-news"

    // Alpha Vantage
    static let alphaVantageBase = "https://www.alphavantage.co/query"

    // NewsAPI
    static let newsAPIBase = "https://newsapi.org/v2"
    static let newsEverything = "/everything"

    // Anthropic Claude
    static let anthropicBase = "https://api.anthropic.com/v1"
    static let anthropicMessages = "/messages"
}

struct AppConstants {
    static let appName = "PortfolioAI"
    static let defaultCurrency = "USD"
    static let maxWatchlistItems = 50
    static let maxPortfolioHoldings = 100
    static let refreshInterval: TimeInterval = 60 // seconds
    static let aiModelVersion = "claude-3-5-sonnet-20241022"
}

struct UserDefaultsKeys {
    static let currentUser = "currentUser"
    static let portfolio = "portfolio"
    static let watchlist = "watchlist"
    static let alerts = "alerts"
    static let isOnboarded = "isOnboarded"
}
