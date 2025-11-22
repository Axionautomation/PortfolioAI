//
//  MainTabView.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var notificationService = NotificationService.shared

    var body: some View {
        TabView {
            NavigationView {
                DashboardView()
            }
            .tabItem {
                Label("Dashboard", systemImage: "chart.line.uptrend.xyaxis")
            }

            NavigationView {
                PortfolioView()
            }
            .tabItem {
                Label("Portfolio", systemImage: "briefcase")
            }

            NavigationView {
                WatchlistView()
            }
            .tabItem {
                Label("Watchlist", systemImage: "star")
            }

            NavigationView {
                NewsFeedView()
            }
            .tabItem {
                Label("News", systemImage: "newspaper")
            }

            NavigationView {
                AIAssistantView()
            }
            .tabItem {
                Label("AI", systemImage: "sparkles")
            }

            NavigationView {
                AlertsView()
            }
            .tabItem {
                Label("Alerts", systemImage: "bell")
            }
            .badge(notificationService.unreadCount > 0 ? notificationService.unreadCount : nil)

            NavigationView {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: "gear")
            }
        }
        .accentColor(.blue)
    }
}

#Preview {
    MainTabView()
}
