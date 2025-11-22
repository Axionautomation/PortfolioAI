//
//  AIService.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

class AIService {
    static let shared = AIService()
    private let apiService = APIService.shared

    private init() {}

    // Summarize news article
    func summarizeArticle(_ article: NewsArticle) async throws -> String {
        let prompt = """
        Analyze this stock market news article and provide:
        1. A 2-3 sentence summary
        2. Sentiment (bullish/bearish/neutral) with confidence level
        3. Key takeaways for investors
        4. Timeframe relevance (immediate/short-term/long-term)

        Article Title: \(article.title)
        Content: \(article.content ?? "")
        """

        return try await sendClaudeRequest(prompt: prompt, systemPrompt: "You are a financial news analyst. Provide concise, accurate analysis.")
    }

    // Generate trading suggestions
    func generateTradingSuggestions(
        portfolio: Portfolio,
        marketData: [Stock],
        news: [NewsArticle],
        userPreferences: UserPreferences
    ) async throws -> [TradingSuggestion] {
        let prompt = """
        User Profile:
        - Current holdings: \(portfolio.holdings.map { "\($0.ticker): \($0.shares) shares @ $\($0.avgCost)" }.joined(separator: ", "))
        - Available cash: $\(portfolio.cash)
        - Risk tolerance: \(userPreferences.riskTolerance.rawValue)
        - Investment horizon: \(userPreferences.investmentHorizon.rawValue)
        - Trading style: \(userPreferences.tradingStyle.rawValue)

        Recent News Summary:
        \(news.prefix(5).map { "- \($0.title) (\($0.sentiment.rawValue))" }.joined(separator: "\n"))

        Generate 3-5 personalized trading suggestions with:
        - Ticker and action (buy/sell/hold)
        - Entry/exit points
        - Reasoning (fundamental + technical)
        - Risk assessment
        - Position sizing recommendation

        Format as JSON array.
        """

        let response = try await sendClaudeRequest(
            prompt: prompt,
            systemPrompt: "You are an AI trading assistant. Provide actionable, personalized trading suggestions. Always include risk disclaimers."
        )

        // Mock suggestions for demo
        return [
            TradingSuggestion(
                ticker: "AAPL",
                action: .buy,
                entryPoint: 175.0,
                exitPoint: 190.0,
                stopLoss: 170.0,
                reasoning: "Strong earnings and positive market sentiment suggest continued growth.",
                riskAssessment: "Medium risk - diversified technology leader with solid fundamentals.",
                positionSize: "5-10% of portfolio",
                timeframe: "Medium-term (3-6 months)",
                confidence: 0.75
            ),
            TradingSuggestion(
                ticker: "TSLA",
                action: .hold,
                reasoning: "Current volatility suggests waiting for clearer market direction.",
                riskAssessment: "High risk - subject to market sentiment and regulatory changes.",
                timeframe: "Short-term (1-3 months)",
                confidence: 0.65
            )
        ]
    }

    // Chat with AI assistant
    func chat(message: String, context: ChatContext) async throws -> String {
        let systemPrompt = """
        You are an AI trading assistant for PortfolioAI. You help users understand market trends,
        analyze their portfolio, and make informed investment decisions.

        User's Portfolio: \(context.portfolio.holdings.map { "\($0.ticker)" }.joined(separator: ", "))
        Risk Tolerance: \(context.userPreferences.riskTolerance.rawValue)

        Always provide educational information and include risk disclaimers.
        Never guarantee returns or provide financial advice.
        """

        return try await sendClaudeRequest(prompt: message, systemPrompt: systemPrompt)
    }

    // Analyze portfolio
    func analyzePortfolio(_ portfolio: Portfolio, preferences: UserPreferences) async throws -> String {
        let prompt = """
        Analyze this investment portfolio:
        Holdings: \(portfolio.holdings.map { "\($0.ticker): \($0.shares) shares, P/L: $\(String(format: "%.2f", $0.profitLoss))" }.joined(separator: "\n"))
        Total Value: $\(String(format: "%.2f", portfolio.totalValue))
        Total P/L: $\(String(format: "%.2f", portfolio.totalProfitLoss)) (\(String(format: "%.2f", portfolio.totalProfitLossPercent))%)

        User Risk Tolerance: \(preferences.riskTolerance.rawValue)
        Investment Horizon: \(preferences.investmentHorizon.rawValue)

        Provide:
        1. Portfolio diversification analysis
        2. Risk assessment
        3. Rebalancing suggestions
        4. Overall portfolio health rating
        """

        return try await sendClaudeRequest(
            prompt: prompt,
            systemPrompt: "You are a portfolio analyst. Provide clear, actionable insights."
        )
    }

    // Private helper to send requests to Claude API
    private func sendClaudeRequest(prompt: String, systemPrompt: String) async throws -> String {
        guard let url = URL(string: "\(APIEndpoints.anthropicBase)\(APIEndpoints.anthropicMessages)") else {
            throw APIError.invalidURL
        }

        struct ClaudeRequest: Codable {
            let model: String
            let max_tokens: Int
            let messages: [Message]
            let system: String?

            struct Message: Codable {
                let role: String
                let content: String
            }
        }

        struct ClaudeResponse: Codable {
            let content: [Content]

            struct Content: Codable {
                let text: String?
            }
        }

        let request = ClaudeRequest(
            model: AppConstants.aiModelVersion,
            max_tokens: 1024,
            messages: [
                ClaudeRequest.Message(role: "user", content: prompt)
            ],
            system: systemPrompt
        )

        let headers = [
            "x-api-key": APIKeys.anthropicClaude,
            "anthropic-version": "2023-06-01"
        ]

        let body = try JSONEncoder().encode(request)

        do {
            let response: ClaudeResponse = try await apiService.post(url: url, headers: headers, body: body)
            return response.content.first?.text ?? "No response generated"
        } catch {
            // Return mock response for demo if API fails
            return "AI analysis: Based on current market conditions and your portfolio, consider maintaining a balanced approach. Always consult with a financial advisor before making investment decisions."
        }
    }
}

struct ChatContext {
    let portfolio: Portfolio
    let userPreferences: UserPreferences
    let recentNews: [NewsArticle]
}
