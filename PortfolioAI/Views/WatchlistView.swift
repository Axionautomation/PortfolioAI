//
//  WatchlistView.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import SwiftUI

struct WatchlistView: View {
    @StateObject private var portfolioService = PortfolioService.shared
    @State private var showAddStock = false
    @State private var stockPrices: [String: Stock] = [:]
    @State private var isRefreshing = false

    var body: some View {
        VStack {
            if portfolioService.watchlist.isEmpty {
                EmptyWatchlistView()
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(portfolioService.watchlist) { item in
                            WatchlistItemCard(
                                item: item,
                                stock: stockPrices[item.ticker],
                                onDelete: {
                                    portfolioService.removeFromWatchlist(id: item.id)
                                }
                            )
                        }
                    }
                    .padding()
                }
            }
        }
        .background(Color.appBackground)
        .navigationTitle("Watchlist")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAddStock = true }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAddStock) {
            AddToWatchlistView()
        }
        .refreshable {
            await refreshPrices()
        }
        .task {
            await refreshPrices()
        }
    }

    @MainActor
    private func refreshPrices() async {
        isRefreshing = true

        let tickers = portfolioService.watchlist.map { $0.ticker }

        do {
            let stocks = try await StockDataService.shared.fetchMultipleQuotes(tickers: tickers)
            stockPrices = Dictionary(uniqueKeysWithValues: stocks.map { ($0.ticker, $0) })
        } catch {
            print("Error refreshing watchlist prices: \(error)")
        }

        isRefreshing = false
    }
}

struct WatchlistItemCard: View {
    let item: WatchlistItem
    let stock: Stock?
    let onDelete: () -> Void

    @State private var showDetail = false

    var body: some View {
        Button(action: { showDetail = true }) {
            VStack(spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.ticker)
                            .font(.title3)
                            .fontWeight(.bold)

                        if let stock = stock, let name = stock.name {
                            Text(name)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }

                    Spacer()

                    if let stock = stock {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(stock.currentPrice.asCurrency)
                                .font(.headline)

                            HStack(spacing: 4) {
                                Image(systemName: stock.isPositive ? "arrow.up.right" : "arrow.down.right")
                                Text(stock.changePercent?.asPercentage ?? "0%")
                            }
                            .font(.subheadline)
                            .foregroundColor(stock.isPositive ? .primaryGreen : .primaryRed)
                        }
                    } else {
                        ProgressView()
                    }
                }

                if let notes = item.notes, !notes.isEmpty {
                    Divider()

                    HStack {
                        Text(notes)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                        Spacer()
                    }
                }

                if !item.alerts.isEmpty {
                    Divider()

                    HStack {
                        Image(systemName: "bell.fill")
                            .font(.caption)
                            .foregroundColor(.blue)

                        Text("\(item.alerts.filter { $0.enabled }.count) active alert(s)")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()
                    }
                }
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Remove from Watchlist", systemImage: "trash")
            }
        }
        .sheet(isPresented: $showDetail) {
            WatchlistDetailView(item: item, stock: stock)
        }
    }
}

struct EmptyWatchlistView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "star")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("No Stocks in Watchlist")
                .font(.headline)

            Text("Add stocks to your watchlist to track their performance")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

struct AddToWatchlistView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var portfolioService = PortfolioService.shared

    @State private var searchText = ""
    @State private var searchResults: [Stock] = []
    @State private var notes = ""
    @State private var isSearching = false

    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)

                    TextField("Search stocks...", text: $searchText)
                        .textInputAutocapitalization(.characters)
                        .onChange(of: searchText) { _, newValue in
                            if !newValue.isEmpty {
                                performSearch(query: newValue)
                            }
                        }

                    if isSearching {
                        ProgressView()
                    }
                }
                .padding()
                .background(Color.cardBackground)
                .cornerRadius(10)
                .padding()

                // Search Results
                if searchResults.isEmpty && !searchText.isEmpty {
                    Text("No results found")
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    List(searchResults) { stock in
                        Button(action: {
                            addToWatchlist(stock)
                        }) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(stock.ticker)
                                        .font(.headline)
                                    if let name = stock.name {
                                        Text(name)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }

                                Spacer()

                                Text(stock.currentPrice.asCurrency)
                                    .font(.subheadline)
                            }
                        }
                    }
                }
            }
            .background(Color.appBackground)
            .navigationTitle("Add to Watchlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func performSearch(query: String) {
        isSearching = true

        Task {
            do {
                let results = try await StockDataService.shared.searchStocks(query: query)
                await MainActor.run {
                    searchResults = results
                    isSearching = false
                }
            } catch {
                await MainActor.run {
                    isSearching = false
                }
            }
        }
    }

    private func addToWatchlist(_ stock: Stock) {
        portfolioService.addToWatchlist(ticker: stock.ticker, notes: nil)
        dismiss()
    }
}

struct WatchlistDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var portfolioService = PortfolioService.shared

    let item: WatchlistItem
    let stock: Stock?

    @State private var notes: String
    @State private var showAddAlert = false

    init(item: WatchlistItem, stock: Stock?) {
        self.item = item
        self.stock = stock
        _notes = State(initialValue: item.notes ?? "")
    }

    var body: some View {
        NavigationView {
            Form {
                // Stock Info
                Section("Stock Information") {
                    if let stock = stock {
                        HStack {
                            Text("Current Price")
                            Spacer()
                            Text(stock.currentPrice.asCurrency)
                                .fontWeight(.semibold)
                        }

                        if let change = stock.changePercent {
                            HStack {
                                Text("Change")
                                Spacer()
                                Text(change.asPercentage)
                                    .foregroundColor(stock.isPositive ? .primaryGreen : .primaryRed)
                            }
                        }
                    }
                }

                // Notes
                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }

                // Alerts
                Section {
                    ForEach(item.alerts) { alert in
                        AlertConfigRow(alert: alert)
                    }

                    Button(action: { showAddAlert = true }) {
                        Label("Add Price Alert", systemImage: "plus.circle")
                    }
                } header: {
                    Text("Price Alerts")
                }
            }
            .navigationTitle(item.ticker)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                }
            }
            .sheet(isPresented: $showAddAlert) {
                AddAlertView(ticker: item.ticker, onSave: { alert in
                    var updatedAlerts = item.alerts
                    updatedAlerts.append(alert)
                    portfolioService.updateWatchlistItem(
                        id: item.id,
                        notes: notes.isEmpty ? nil : notes,
                        alerts: updatedAlerts
                    )
                })
            }
        }
    }

    private func saveChanges() {
        portfolioService.updateWatchlistItem(
            id: item.id,
            notes: notes.isEmpty ? nil : notes,
            alerts: item.alerts
        )
        dismiss()
    }
}

struct AlertConfigRow: View {
    let alert: StockAlert

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(alert.type.rawValue.capitalized)
                    .font(.subheadline)

                if let targetPrice = alert.condition.targetPrice {
                    Text("Target: \(targetPrice.asCurrency)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Circle()
                .fill(alert.enabled ? Color.green : Color.gray)
                .frame(width: 8, height: 8)
        }
    }
}

struct AddAlertView: View {
    @Environment(\.dismiss) private var dismiss

    let ticker: String
    let onSave: (StockAlert) -> Void

    @State private var alertType: AlertType = .price
    @State private var targetPrice = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Alert Type") {
                    Picker("Type", selection: $alertType) {
                        Text("Price").tag(AlertType.price)
                        Text("News").tag(AlertType.news)
                        Text("Technical").tag(AlertType.technical)
                    }
                    .pickerStyle(.segmented)
                }

                if alertType == .price {
                    Section("Price Target") {
                        TextField("Target Price", text: $targetPrice)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("Add Alert")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveAlert()
                    }
                    .disabled(targetPrice.isEmpty && alertType == .price)
                }
            }
        }
    }

    private func saveAlert() {
        var condition = AlertCondition()

        if alertType == .price, let price = Double(targetPrice) {
            condition.targetPrice = price
        }

        let alert = StockAlert(
            type: alertType,
            condition: condition,
            enabled: true
        )

        onSave(alert)
        dismiss()
    }
}

#Preview {
    NavigationView {
        WatchlistView()
    }
}
