//
//  Alert.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

struct Alert: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var type: NotificationType
    var ticker: String?
    var message: String
    var triggeredAt: Date
    var read: Bool
    var actionTaken: String?
    var priority: AlertPriority

    init(id: UUID = UUID(),
         userId: UUID,
         type: NotificationType,
         ticker: String? = nil,
         message: String,
         triggeredAt: Date = Date(),
         read: Bool = false,
         actionTaken: String? = nil,
         priority: AlertPriority = .normal) {
        self.id = id
        self.userId = userId
        self.type = type
        self.ticker = ticker
        self.message = message
        self.triggeredAt = triggeredAt
        self.read = read
        self.actionTaken = actionTaken
        self.priority = priority
    }

    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: triggeredAt, relativeTo: Date())
    }
}

enum NotificationType: String, Codable {
    case price
    case news
    case aiSuggestion
    case technical
    case sentiment

    var icon: String {
        switch self {
        case .price: return "dollarsign.circle.fill"
        case .news: return "newspaper.fill"
        case .aiSuggestion: return "sparkles"
        case .technical: return "chart.line.uptrend.xyaxis"
        case .sentiment: return "chart.bar.fill"
        }
    }
}

enum AlertPriority: String, Codable {
    case low
    case normal
    case high
    case critical

    var displayName: String {
        rawValue.capitalized
    }
}
