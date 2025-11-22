//
//  PortfolioService.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation
import Combine

class PortfolioService: ObservableObject {
    static let shared = PortfolioService()

    @Published var portfolio: Portfolio?
    @Published var watchlist: [WatchlistItem] = []

    private init() {
        loadPortfolio()
        loadWatchlist()
    }

    // MARK: - Portfolio Management

    func savePortfolio(_ portfolio: Portfolio) {
        self.portfolio = portfolio
        if let encoded = try? JSONEncoder().encode(portfolio) {
            UserDefaults.standard.set(encoded, forKey: UserDefaultsKeys.portfolio)
        }
    }

    func loadPortfolio() {
        guard let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.portfolio),
              let portfolio = try? JSONDecoder().decode(Portfolio.self, from: data) else {
            return
        }
        self.portfolio = portfolio
    }

    func addHolding(ticker: String, shares: Double, avgCost: Double) {
        guard var portfolio = portfolio else { return }

        let holding = Holding(
            ticker: ticker,
            shares: shares,
            avgCost: avgCost,
            currentPrice: avgCost
        )

        portfolio.holdings.append(holding)
        portfolio.lastUpdated = Date()
        savePortfolio(portfolio)
    }

    func updateHolding(id: UUID, shares: Double, avgCost: Double) {
        guard var portfolio = portfolio,
              let index = portfolio.holdings.firstIndex(where: { $0.id == id }) else {
            return
        }

        portfolio.holdings[index].shares = shares
        portfolio.holdings[index].avgCost = avgCost
        portfolio.holdings[index].lastUpdated = Date()
        portfolio.lastUpdated = Date()
        savePortfolio(portfolio)
    }

    func removeHolding(id: UUID) {
        guard var portfolio = portfolio else { return }
        portfolio.holdings.removeAll { $0.id == id }
        portfolio.lastUpdated = Date()
        savePortfolio(portfolio)
    }

    func updatePortfolioPrices(stocks: [Stock]) {
        guard var portfolio = portfolio else { return }

        for stock in stocks {
            if let index = portfolio.holdings.firstIndex(where: { $0.ticker == stock.ticker }) {
                portfolio.holdings[index].currentPrice = stock.currentPrice
                portfolio.holdings[index].lastUpdated = Date()
            }
        }

        portfolio.lastUpdated = Date()
        savePortfolio(portfolio)
    }

    // MARK: - Watchlist Management

    func saveWatchlist(_ watchlist: [WatchlistItem]) {
        self.watchlist = watchlist
        if let encoded = try? JSONEncoder().encode(watchlist) {
            UserDefaults.standard.set(encoded, forKey: UserDefaultsKeys.watchlist)
        }
    }

    func loadWatchlist() {
        guard let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.watchlist),
              let watchlist = try? JSONDecoder().decode([WatchlistItem].self, from: data) else {
            return
        }
        self.watchlist = watchlist
    }

    func addToWatchlist(ticker: String, notes: String? = nil) {
        guard !watchlist.contains(where: { $0.ticker == ticker }) else { return }

        let item = WatchlistItem(ticker: ticker, notes: notes)
        watchlist.append(item)
        saveWatchlist(watchlist)
    }

    func removeFromWatchlist(id: UUID) {
        watchlist.removeAll { $0.id == id }
        saveWatchlist(watchlist)
    }

    func updateWatchlistItem(id: UUID, notes: String?, alerts: [StockAlert]) {
        guard let index = watchlist.firstIndex(where: { $0.id == id }) else { return }

        watchlist[index].notes = notes
        watchlist[index].alerts = alerts
        saveWatchlist(watchlist)
    }

    // MARK: - Data Refresh

    func refreshPortfolio() async {
        guard let portfolio = portfolio else { return }

        let tickers = portfolio.holdings.map { $0.ticker }

        do {
            let stocks = try await StockDataService.shared.fetchMultipleQuotes(tickers: tickers)
            await MainActor.run {
                updatePortfolioPrices(stocks: stocks)
            }
        } catch {
            print("Error refreshing portfolio: \(error)")
        }
    }
}
