//
//  NewsArticle.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

struct NewsArticle: Codable, Identifiable, Hashable {
    let id: UUID
    var title: String
    var source: String
    var url: String
    var publishedAt: Date
    var content: String?
    var aiSummary: String?
    var sentiment: Sentiment
    var mentionedTickers: [String]
    var relevanceScore: Double?
    var category: String?
    var imageUrl: String?

    init(id: UUID = UUID(),
         title: String,
         source: String,
         url: String,
         publishedAt: Date,
         content: String? = nil,
         aiSummary: String? = nil,
         sentiment: Sentiment = .neutral,
         mentionedTickers: [String] = [],
         relevanceScore: Double? = nil,
         category: String? = nil,
         imageUrl: String? = nil) {
        self.id = id
        self.title = title
        self.source = source
        self.url = url
        self.publishedAt = publishedAt
        self.content = content
        self.aiSummary = aiSummary
        self.sentiment = sentiment
        self.mentionedTickers = mentionedTickers
        self.relevanceScore = relevanceScore
        self.category = category
        self.imageUrl = imageUrl
    }

    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: publishedAt, relativeTo: Date())
    }
}

enum Sentiment: String, Codable, CaseIterable {
    case bullish
    case bearish
    case neutral

    var displayName: String {
        rawValue.capitalized
    }

    var emoji: String {
        switch self {
        case .bullish: return "📈"
        case .bearish: return "📉"
        case .neutral: return "➡️"
        }
    }
}
