//
//  PortfolioView.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import SwiftUI

struct PortfolioView: View {
    @StateObject private var portfolioService = PortfolioService.shared
    @State private var showAddHolding = false
    @State private var isRefreshing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let portfolio = portfolioService.portfolio {
                    // Summary Header
                    PortfolioHeader(portfolio: portfolio)

                    // Holdings List
                    if portfolio.holdings.isEmpty {
                        EmptyStateView()
                    } else {
                        HoldingsList(holdings: portfolio.holdings)
                    }
                } else {
                    ProgressView("Loading portfolio...")
                }
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle("Portfolio")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAddHolding = true }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAddHolding) {
            AddHoldingView()
        }
        .refreshable {
            await refreshPortfolio()
        }
    }

    private func refreshPortfolio() async {
        await portfolioService.refreshPortfolio()
    }
}

struct PortfolioHeader: View {
    let portfolio: Portfolio

    var body: some View {
        VStack(spacing: 16) {
            Text("Total Value")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text(portfolio.totalValue.asCurrency)
                .font(.system(size: 42, weight: .bold))

            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("P/L")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(portfolio.totalProfitLoss.asCurrency)
                        .font(.headline)
                        .foregroundColor(portfolio.isProfit ? .primaryGreen : .primaryRed)
                }

                Divider()
                    .frame(height: 30)

                VStack(spacing: 4) {
                    Text("Return")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(portfolio.totalProfitLossPercent.asPercentage)
                        .font(.headline)
                        .foregroundColor(portfolio.isProfit ? .primaryGreen : .primaryRed)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

struct HoldingsList: View {
    let holdings: [Holding]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Holdings")
                .font(.headline)

            ForEach(holdings) { holding in
                NavigationLink(destination: HoldingDetailView(holding: holding)) {
                    HoldingRow(holding: holding)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

struct HoldingRow: View {
    let holding: Holding

    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(holding.ticker)
                        .font(.headline)
                    Text("\(String(format: "%.2f", holding.shares)) shares")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(holding.totalValue.asCurrency)
                        .font(.headline)
                    HStack(spacing: 4) {
                        Image(systemName: holding.isProfit ? "arrow.up.right" : "arrow.down.right")
                            .font(.caption)
                        Text(holding.profitLoss.asCurrency)
                    }
                    .font(.caption)
                    .foregroundColor(holding.isProfit ? .primaryGreen : .primaryRed)
                }
            }

            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Avg Cost")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(holding.avgCost.asCurrency)
                        .font(.subheadline)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Current Price")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(holding.currentPrice.asCurrency)
                        .font(.subheadline)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Return")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(holding.profitLossPercent.asPercentage)
                        .font(.subheadline)
                        .foregroundColor(holding.isProfit ? .primaryGreen : .primaryRed)
                }
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.pie")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("No Holdings")
                .font(.headline)

            Text("Add your first holding to start tracking your portfolio")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

struct AddHoldingView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var portfolioService = PortfolioService.shared

    @State private var ticker = ""
    @State private var shares = ""
    @State private var avgCost = ""
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Stock Information") {
                    TextField("Ticker Symbol", text: $ticker)
                        .textInputAutocapitalization(.characters)

                    TextField("Number of Shares", text: $shares)
                        .keyboardType(.decimalPad)

                    TextField("Average Cost per Share", text: $avgCost)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Add Holding")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addHolding()
                    }
                    .disabled(ticker.isEmpty || shares.isEmpty || avgCost.isEmpty)
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func addHolding() {
        guard let sharesValue = Double(shares),
              let avgCostValue = Double(avgCost) else {
            errorMessage = "Please enter valid numbers"
            showError = true
            return
        }

        portfolioService.addHolding(
            ticker: ticker.uppercased(),
            shares: sharesValue,
            avgCost: avgCostValue
        )

        dismiss()
    }
}

struct HoldingDetailView: View {
    let holding: Holding

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Summary
                VStack(spacing: 12) {
                    Text(holding.ticker)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(holding.currentPrice.asCurrency)
                        .font(.title)

                    HStack(spacing: 20) {
                        VStack(spacing: 4) {
                            Text("P/L")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(holding.profitLoss.asCurrency)
                                .font(.headline)
                                .foregroundColor(holding.isProfit ? .primaryGreen : .primaryRed)
                        }

                        VStack(spacing: 4) {
                            Text("Return")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(holding.profitLossPercent.asPercentage)
                                .font(.headline)
                                .foregroundColor(holding.isProfit ? .primaryGreen : .primaryRed)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.cardBackground)
                .cornerRadius(12)

                // Details
                VStack(spacing: 12) {
                    DetailRow(label: "Shares", value: String(format: "%.2f", holding.shares))
                    DetailRow(label: "Average Cost", value: holding.avgCost.asCurrency)
                    DetailRow(label: "Current Price", value: holding.currentPrice.asCurrency)
                    DetailRow(label: "Total Cost", value: holding.totalCost.asCurrency)
                    DetailRow(label: "Total Value", value: holding.totalValue.asCurrency)
                }
                .padding()
                .background(Color.cardBackground)
                .cornerRadius(12)
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle(holding.ticker)
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

#Preview {
    NavigationView {
        PortfolioView()
    }
}
