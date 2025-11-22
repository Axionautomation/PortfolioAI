//
//  Portfolio.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

struct Portfolio: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var holdings: [Holding]
    var cash: Double
    var lastUpdated: Date

    init(id: UUID = UUID(),
         userId: UUID,
         holdings: [Holding] = [],
         cash: Double = 0,
         lastUpdated: Date = Date()) {
        self.id = id
        self.userId = userId
        self.holdings = holdings
        self.cash = cash
        self.lastUpdated = lastUpdated
    }

    var totalValue: Double {
        let holdingsValue = holdings.reduce(0) { $0 + $1.totalValue }
        return holdingsValue + cash
    }

    var totalCost: Double {
        holdings.reduce(0) { $0 + $1.totalCost } + cash
    }

    var totalProfitLoss: Double {
        holdings.reduce(0) { $0 + $1.profitLoss }
    }

    var totalProfitLossPercent: Double {
        guard totalCost > 0 else { return 0 }
        return (totalProfitLoss / (totalCost)) * 100
    }

    var isProfit: Bool {
        totalProfitLoss >= 0
    }

    var holdingsValue: Double {
        holdings.reduce(0) { $0 + $1.totalValue }
    }
}
