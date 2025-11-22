//
//  User.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

struct User: Codable, Identifiable {
    let id: UUID
    var email: String
    var preferences: UserPreferences
    let createdAt: Date

    init(id: UUID = UUID(), email: String, preferences: UserPreferences = UserPreferences(), createdAt: Date = Date()) {
        self.id = id
        self.email = email
        self.preferences = preferences
        self.createdAt = createdAt
    }
}

struct UserPreferences: Codable {
    var riskTolerance: RiskTolerance
    var investmentHorizon: InvestmentHorizon
    var alertFrequency: AlertFrequency
    var preferredSources: [String]
    var tradingStyle: TradingStyle

    init(riskTolerance: RiskTolerance = .moderate,
         investmentHorizon: InvestmentHorizon = .medium,
         alertFrequency: AlertFrequency = .digest,
         preferredSources: [String] = [],
         tradingStyle: TradingStyle = .position) {
        self.riskTolerance = riskTolerance
        self.investmentHorizon = investmentHorizon
        self.alertFrequency = alertFrequency
        self.preferredSources = preferredSources
        self.tradingStyle = tradingStyle
    }
}

enum RiskTolerance: String, Codable, CaseIterable {
    case conservative
    case moderate
    case aggressive

    var displayName: String {
        rawValue.capitalized
    }
}

enum InvestmentHorizon: String, Codable, CaseIterable {
    case short
    case medium
    case long

    var displayName: String {
        rawValue.capitalized
    }
}

enum AlertFrequency: String, Codable, CaseIterable {
    case realtime
    case digest
    case minimal

    var displayName: String {
        rawValue.capitalized
    }
}

enum TradingStyle: String, Codable, CaseIterable {
    case day
    case swing
    case position
    case hodl

    var displayName: String {
        switch self {
        case .day: return "Day Trading"
        case .swing: return "Swing Trading"
        case .position: return "Position Trading"
        case .hodl: return "Long-term Hold"
        }
    }
}
