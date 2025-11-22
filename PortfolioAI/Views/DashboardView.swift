//
//  DashboardView.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var portfolioService = PortfolioService.shared
    @StateObject private var notificationService = NotificationService.shared
    @State private var isRefreshing = false
    @State private var aiSummary = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Portfolio Summary Card
                if let portfolio = portfolioService.portfolio {
                    PortfolioSummaryCard(portfolio: portfolio)
                }

                // AI Daily Summary
                if !aiSummary.isEmpty {
                    AISummaryCard(summary: aiSummary)
                }

                // Quick Stats
                QuickStatsView()

                // Recent Alerts
                if !notificationService.alerts.isEmpty {
                    RecentAlertsSection()
                }

                // Top Movers
                TopMoversSection()
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle("Dashboard")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: refreshData) {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(isRefreshing)
            }
        }
        .task {
            await loadAISummary()
        }
    }

    private func refreshData() {
        isRefreshing = true

        Task {
            await portfolioService.refreshPortfolio()
            await loadAISummary()

            await MainActor.run {
                isRefreshing = false
            }
        }
    }

    private func loadAISummary() async {
        guard let portfolio = portfolioService.portfolio,
              let user = AuthService.shared.currentUser else {
            return
        }

        do {
            let summary = try await AIService.shared.analyzePortfolio(
                portfolio,
                preferences: user.preferences
            )

            await MainActor.run {
                aiSummary = summary
            }
        } catch {
            print("Error loading AI summary: \(error)")
        }
    }
}

struct PortfolioSummaryCard: View {
    let portfolio: Portfolio

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Portfolio Value")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Spacer()
            }

            HStack(alignment: .firstTextBaseline) {
                Text(portfolio.totalValue.asCurrency)
                    .font(.system(size: 36, weight: .bold))

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: portfolio.isProfit ? "arrow.up.right" : "arrow.down.right")
                        Text(portfolio.totalProfitLoss.asCurrency)
                    }
                    .foregroundColor(portfolio.isProfit ? .primaryGreen : .primaryRed)
                    .font(.headline)

                    Text(portfolio.totalProfitLossPercent.asPercentage)
                        .foregroundColor(portfolio.isProfit ? .primaryGreen : .primaryRed)
                        .font(.subheadline)
                }
            }

            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Holdings")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(portfolio.holdingsValue.asCurrency)
                        .font(.headline)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Cash")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(portfolio.cash.asCurrency)
                        .font(.headline)
                }
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

struct AISummaryCard: View {
    let summary: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.blue)
                Text("AI Insights")
                    .font(.headline)
            }

            Text(summary)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

struct QuickStatsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Market Overview")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatCard(title: "S&P 500", value: "+1.2%", isPositive: true)
                StatCard(title: "NASDAQ", value: "+1.8%", isPositive: true)
                StatCard(title: "DOW", value: "-0.3%", isPositive: false)
                StatCard(title: "Russell", value: "+0.5%", isPositive: true)
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let isPositive: Bool

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)

            Text(value)
                .font(.headline)
                .foregroundColor(isPositive ? .primaryGreen : .primaryRed)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(8)
    }
}

struct RecentAlertsSection: View {
    @StateObject private var notificationService = NotificationService.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Alerts")
                    .font(.headline)

                Spacer()

                NavigationLink(destination: AlertsView()) {
                    Text("View All")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }

            ForEach(notificationService.alerts.prefix(3)) { alert in
                AlertRow(alert: alert)
            }
        }
    }
}

struct AlertRow: View {
    let alert: Alert

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: alert.type.icon)
                .foregroundColor(.blue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                if let ticker = alert.ticker {
                    Text(ticker)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Text(alert.message)
                    .font(.subheadline)
                    .lineLimit(2)
            }

            Spacer()

            Text(alert.timeAgo)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(alert.read ? Color.cardBackground : Color.cardBackground.opacity(0.8))
        .cornerRadius(8)
    }
}

struct TopMoversSection: View {
    @State private var topGainers: [Stock] = []
    @State private var topLosers: [Stock] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Movers")
                .font(.headline)

            // Mock data
            VStack(spacing: 8) {
                StockMoverRow(ticker: "NVDA", name: "NVIDIA", change: 5.2, price: 495.00)
                StockMoverRow(ticker: "TSLA", name: "Tesla", change: 3.8, price: 245.00)
                StockMoverRow(ticker: "AAPL", name: "Apple", change: -1.2, price: 175.00)
            }
        }
    }
}

struct StockMoverRow: View {
    let ticker: String
    let name: String
    let change: Double
    let price: Double

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(ticker)
                    .font(.headline)
                Text(name)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(price.asCurrency)
                    .font(.headline)
                Text(change.asPercentage)
                    .font(.caption)
                    .foregroundColor(change >= 0 ? .primaryGreen : .primaryRed)
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(8)
    }
}

#Preview {
    NavigationView {
        DashboardView()
    }
}
