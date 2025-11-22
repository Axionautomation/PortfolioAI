//
//  SettingsView.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var authService = AuthService.shared
    @State private var showSignOutConfirmation = false

    var body: some View {
        Form {
            // User Profile
            if let user = authService.currentUser {
                Section("Profile") {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.blue)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.email)
                                .font(.headline)
                            Text("Member since \(user.createdAt.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }

                // Preferences
                Section("Trading Preferences") {
                    NavigationLink(destination: PreferencesView()) {
                        HStack {
                            Image(systemName: "slider.horizontal.3")
                                .foregroundColor(.blue)
                            Text("Investment Preferences")
                        }
                    }
                }
            }

            // App Settings
            Section("App Settings") {
                NavigationLink(destination: NotificationSettingsView()) {
                    HStack {
                        Image(systemName: "bell.badge")
                            .foregroundColor(.orange)
                        Text("Notifications")
                    }
                }

                NavigationLink(destination: Text("Display Settings")) {
                    HStack {
                        Image(systemName: "paintbrush")
                            .foregroundColor(.purple)
                        Text("Appearance")
                    }
                }
            }

            // Data & Privacy
            Section("Data & Privacy") {
                Button(action: {}) {
                    HStack {
                        Image(systemName: "arrow.down.doc")
                            .foregroundColor(.green)
                        Text("Export Data")
                    }
                }

                Button(role: .destructive, action: {}) {
                    HStack {
                        Image(systemName: "trash")
                        Text("Clear All Data")
                    }
                }
            }

            // About
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }

                Link(destination: URL(string: "https://example.com/privacy")!) {
                    HStack {
                        Image(systemName: "hand.raised")
                            .foregroundColor(.blue)
                        Text("Privacy Policy")
                    }
                }

                Link(destination: URL(string: "https://example.com/terms")!) {
                    HStack {
                        Image(systemName: "doc.text")
                            .foregroundColor(.blue)
                        Text("Terms of Service")
                    }
                }
            }

            // Disclaimer
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("⚠️ Investment Disclaimer")
                        .font(.headline)

                    Text("This app provides educational information only and is not financial advice. All investments involve risk. Past performance does not guarantee future results. Always consult with a qualified financial advisor before making investment decisions.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }

            // Sign Out
            if authService.isAuthenticated {
                Section {
                    Button(role: .destructive, action: {
                        showSignOutConfirmation = true
                    }) {
                        HStack {
                            Spacer()
                            Text("Sign Out")
                            Spacer()
                        }
                    }
                }
            }
        }
        .navigationTitle("Settings")
        .confirmationDialog("Sign Out", isPresented: $showSignOutConfirmation) {
            Button("Sign Out", role: .destructive) {
                authService.signOut()
            }
        } message: {
            Text("Are you sure you want to sign out?")
        }
    }
}

struct PreferencesView: View {
    @StateObject private var authService = AuthService.shared
    @State private var preferences: UserPreferences

    init() {
        _preferences = State(initialValue: AuthService.shared.currentUser?.preferences ?? UserPreferences())
    }

    var body: some View {
        Form {
            Section("Risk Profile") {
                Picker("Risk Tolerance", selection: $preferences.riskTolerance) {
                    ForEach(RiskTolerance.allCases, id: \.self) { tolerance in
                        Text(tolerance.displayName).tag(tolerance)
                    }
                }

                Picker("Investment Horizon", selection: $preferences.investmentHorizon) {
                    ForEach(InvestmentHorizon.allCases, id: \.self) { horizon in
                        Text(horizon.displayName).tag(horizon)
                    }
                }

                Picker("Trading Style", selection: $preferences.tradingStyle) {
                    ForEach(TradingStyle.allCases, id: \.self) { style in
                        Text(style.displayName).tag(style)
                    }
                }
            }

            Section("Alerts") {
                Picker("Alert Frequency", selection: $preferences.alertFrequency) {
                    ForEach(AlertFrequency.allCases, id: \.self) { frequency in
                        Text(frequency.displayName).tag(frequency)
                    }
                }
            }

            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("About Your Preferences")
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    Text("These preferences help our AI personalize trading suggestions and news recommendations for you.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Preferences")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    authService.updatePreferences(preferences)
                }
            }
        }
    }
}

struct NotificationSettingsView: View {
    @State private var enablePushNotifications = true
    @State private var priceAlerts = true
    @State private var newsAlerts = true
    @State private var aiSuggestions = true
    @State private var quietHoursEnabled = false
    @State private var quietHoursStart = Date()
    @State private var quietHoursEnd = Date()

    var body: some View {
        Form {
            Section("Push Notifications") {
                Toggle("Enable Notifications", isOn: $enablePushNotifications)
            }

            Section("Alert Types") {
                Toggle("Price Alerts", isOn: $priceAlerts)
                    .disabled(!enablePushNotifications)

                Toggle("News Alerts", isOn: $newsAlerts)
                    .disabled(!enablePushNotifications)

                Toggle("AI Suggestions", isOn: $aiSuggestions)
                    .disabled(!enablePushNotifications)
            }

            Section("Quiet Hours") {
                Toggle("Enable Quiet Hours", isOn: $quietHoursEnabled)
                    .disabled(!enablePushNotifications)

                if quietHoursEnabled {
                    DatePicker("Start", selection: $quietHoursStart, displayedComponents: .hourAndMinute)
                    DatePicker("End", selection: $quietHoursEnd, displayedComponents: .hourAndMinute)
                }
            }

            Section {
                Text("During quiet hours, you won't receive notifications unless they are marked as critical priority.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationView {
        SettingsView()
    }
}
