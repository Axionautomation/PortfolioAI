//
//  NewsFeedView.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import SwiftUI

struct NewsFeedView: View {
    @StateObject private var portfolioService = PortfolioService.shared
    @State private var newsArticles: [NewsArticle] = []
    @State private var isLoading = false
    @State private var selectedFilter: NewsFilter = .all

    enum NewsFilter: String, CaseIterable {
        case all = "All"
        case portfolio = "Portfolio"
        case watchlist = "Watchlist"
        case bullish = "Bullish"
        case bearish = "Bearish"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Filter Pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(NewsFilter.allCases, id: \.self) { filter in
                        FilterPill(
                            title: filter.rawValue,
                            isSelected: selectedFilter == filter
                        ) {
                            selectedFilter = filter
                        }
                    }
                }
                .padding()
            }
            .background(Color.cardBackground)

            // News List
            if isLoading {
                ProgressView("Loading news...")
                    .frame(maxHeight: .infinity)
            } else if filteredNews.isEmpty {
                EmptyNewsView()
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(filteredNews) { article in
                            NewsArticleCard(article: article)
                        }
                    }
                    .padding()
                }
            }
        }
        .background(Color.appBackground)
        .navigationTitle("News Feed")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: loadNews) {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(isLoading)
            }
        }
        .task {
            await loadNews()
        }
    }

    private var filteredNews: [NewsArticle] {
        switch selectedFilter {
        case .all:
            return newsArticles
        case .portfolio:
            guard let portfolio = portfolioService.portfolio else { return [] }
            let tickers = portfolio.holdings.map { $0.ticker }
            return newsArticles.filter { article in
                article.mentionedTickers.contains(where: { tickers.contains($0) })
            }
        case .watchlist:
            let tickers = portfolioService.watchlist.map { $0.ticker }
            return newsArticles.filter { article in
                article.mentionedTickers.contains(where: { tickers.contains($0) })
            }
        case .bullish:
            return newsArticles.filter { $0.sentiment == .bullish }
        case .bearish:
            return newsArticles.filter { $0.sentiment == .bearish }
        }
    }

    @MainActor
    private func loadNews() async {
        isLoading = true

        do {
            let news = try await NewsService.shared.fetchMarketNews()
            newsArticles = news
        } catch {
            print("Error loading news: \(error)")
        }

        isLoading = false
    }
}

struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color.cardBackground)
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

struct NewsArticleCard: View {
    let article: NewsArticle
    @State private var showDetail = false

    var body: some View {
        Button(action: { showDetail = true }) {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    HStack(spacing: 8) {
                        Text(article.source)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Text("•")
                            .foregroundColor(.secondary)

                        Text(article.timeAgo)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    // Sentiment badge
                    HStack(spacing: 4) {
                        Text(article.sentiment.emoji)
                            .font(.caption)
                        Text(article.sentiment.displayName)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(sentimentColor.opacity(0.1))
                    .foregroundColor(sentimentColor)
                    .cornerRadius(6)
                }

                // Title
                Text(article.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(3)

                // AI Summary
                if let summary = article.aiSummary {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.caption)
                            .foregroundColor(.blue)

                        Text(summary)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    .padding(.top, 4)
                }

                // Mentioned Tickers
                if !article.mentionedTickers.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(article.mentionedTickers.prefix(5), id: \.self) { ticker in
                                Text(ticker)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundColor(.blue)
                                    .cornerRadius(4)
                            }
                        }
                    }
                }
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showDetail) {
            NewsDetailView(article: article)
        }
    }

    private var sentimentColor: Color {
        switch article.sentiment {
        case .bullish: return .bullish
        case .bearish: return .bearish
        case .neutral: return .neutral
        }
    }
}

struct EmptyNewsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "newspaper")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("No News Articles")
                .font(.headline)

            Text("Pull to refresh to load the latest market news")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxHeight: .infinity)
    }
}

struct NewsDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let article: NewsArticle

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(article.source)
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            Spacer()

                            Text(article.publishedAt, style: .date)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Text(article.title)
                            .font(.title2)
                            .fontWeight(.bold)

                        // Sentiment
                        HStack(spacing: 4) {
                            Text(article.sentiment.emoji)
                            Text("Sentiment: \(article.sentiment.displayName)")
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(sentimentColor.opacity(0.1))
                        .foregroundColor(sentimentColor)
                        .cornerRadius(8)
                    }

                    Divider()

                    // AI Summary
                    if let summary = article.aiSummary {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "sparkles")
                                    .foregroundColor(.blue)
                                Text("AI Summary")
                                    .font(.headline)
                            }

                            Text(summary)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color.cardBackground)
                        .cornerRadius(8)
                    }

                    // Content
                    if let content = article.content {
                        Text(content)
                            .font(.body)
                    }

                    // Mentioned Tickers
                    if !article.mentionedTickers.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Mentioned Stocks")
                                .font(.headline)

                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
                                ForEach(article.mentionedTickers, id: \.self) { ticker in
                                    Text(ticker)
                                        .font(.subheadline)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.blue.opacity(0.1))
                                        .foregroundColor(.blue)
                                        .cornerRadius(6)
                                }
                            }
                        }
                    }

                    // Read Full Article Button
                    Link(destination: URL(string: article.url)!) {
                        HStack {
                            Text("Read Full Article")
                                .fontWeight(.semibold)
                            Image(systemName: "arrow.up.right")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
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

    private var sentimentColor: Color {
        switch article.sentiment {
        case .bullish: return .bullish
        case .bearish: return .bearish
        case .neutral: return .neutral
        }
    }
}

#Preview {
    NavigationView {
        NewsFeedView()
    }
}
