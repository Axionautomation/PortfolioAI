//
//  TradingSuggestion.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

struct TradingSuggestion: Codable, Identifiable {
    let id: UUID
    var ticker: String
    var action: TradeAction
    var entryPoint: Double?
    var exitPoint: Double?
    var stopLoss: Double?
    var reasoning: String
    var riskAssessment: String
    var positionSize: String?
    var timeframe: String
    var confidence: Double // 0-1
    var generatedAt: Date

    init(id: UUID = UUID(),
         ticker: String,
         action: TradeAction,
         entryPoint: Double? = nil,
         exitPoint: Double? = nil,
         stopLoss: Double? = nil,
         reasoning: String,
         riskAssessment: String,
         positionSize: String? = nil,
         timeframe: String,
         confidence: Double,
         generatedAt: Date = Date()) {
        self.id = id
        self.ticker = ticker
        self.action = action
        self.entryPoint = entryPoint
        self.exitPoint = exitPoint
        self.stopLoss = stopLoss
        self.reasoning = reasoning
        self.riskAssessment = riskAssessment
        self.positionSize = positionSize
        self.timeframe = timeframe
        self.confidence = confidence
        self.generatedAt = generatedAt
    }
}

enum TradeAction: String, Codable {
    case buy
    case sell
    case hold

    var displayName: String {
        rawValue.capitalized
    }

    var color: String {
        switch self {
        case .buy: return "green"
        case .sell: return "red"
        case .hold: return "yellow"
        }
    }
}

struct ChatMessage: Codable, Identifiable {
    let id: UUID
    var content: String
    var isUser: Bool
    var timestamp: Date

    init(id: UUID = UUID(),
         content: String,
         isUser: Bool,
         timestamp: Date = Date()) {
        self.id = id
        self.content = content
        self.isUser = isUser
        self.timestamp = timestamp
    }
}
