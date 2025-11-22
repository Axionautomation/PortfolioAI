//
//  Stock.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

struct Stock: Codable, Identifiable, Hashable {
    let id: UUID
    let ticker: String
    var name: String?
    var currentPrice: Double
    var previousClose: Double?
    var change: Double?
    var changePercent: Double?
    var volume: Int64?
    var marketCap: Int64?
    var lastUpdated: Date

    init(id: UUID = UUID(),
         ticker: String,
         name: String? = nil,
         currentPrice: Double,
         previousClose: Double? = nil,
         change: Double? = nil,
         changePercent: Double? = nil,
         volume: Int64? = nil,
         marketCap: Int64? = nil,
         lastUpdated: Date = Date()) {
        self.id = id
        self.ticker = ticker
        self.name = name
        self.currentPrice = currentPrice
        self.previousClose = previousClose
        self.change = change
        self.changePercent = changePercent
        self.volume = volume
        self.marketCap = marketCap
        self.lastUpdated = lastUpdated
    }

    var isPositive: Bool {
        (change ?? 0) >= 0
    }
}

struct Holding: Codable, Identifiable {
    let id: UUID
    let ticker: String
    var shares: Double
    var avgCost: Double
    var currentPrice: Double
    var lastUpdated: Date

    init(id: UUID = UUID(),
         ticker: String,
         shares: Double,
         avgCost: Double,
         currentPrice: Double,
         lastUpdated: Date = Date()) {
        self.id = id
        self.ticker = ticker
        self.shares = shares
        self.avgCost = avgCost
        self.currentPrice = currentPrice
        self.lastUpdated = lastUpdated
    }

    var totalValue: Double {
        shares * currentPrice
    }

    var totalCost: Double {
        shares * avgCost
    }

    var profitLoss: Double {
        totalValue - totalCost
    }

    var profitLossPercent: Double {
        guard totalCost > 0 else { return 0 }
        return (profitLoss / totalCost) * 100
    }

    var isProfit: Bool {
        profitLoss >= 0
    }
}

struct WatchlistItem: Codable, Identifiable {
    let id: UUID
    let ticker: String
    var addedAt: Date
    var notes: String?
    var alerts: [StockAlert]

    init(id: UUID = UUID(),
         ticker: String,
         addedAt: Date = Date(),
         notes: String? = nil,
         alerts: [StockAlert] = []) {
        self.id = id
        self.ticker = ticker
        self.addedAt = addedAt
        self.notes = notes
        self.alerts = alerts
    }
}

struct StockAlert: Codable, Identifiable {
    let id: UUID
    var type: AlertType
    var condition: AlertCondition
    var enabled: Bool

    init(id: UUID = UUID(),
         type: AlertType,
         condition: AlertCondition,
         enabled: Bool = true) {
        self.id = id
        self.type = type
        self.condition = condition
        self.enabled = enabled
    }
}

enum AlertType: String, Codable {
    case price
    case news
    case technical
    case sentiment
}

struct AlertCondition: Codable {
    var targetPrice: Double?
    var priceAbove: Double?
    var priceBelow: Double?
    var volumeSpike: Double?
    var sentimentChange: String?
}
