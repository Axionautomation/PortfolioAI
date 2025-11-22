//
//  AlertsView.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import SwiftUI

struct AlertsView: View {
    @StateObject private var notificationService = NotificationService.shared
    @State private var showUnreadOnly = false

    var body: some View {
        VStack {
            if notificationService.alerts.isEmpty {
                EmptyAlertsView()
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        // Filter Toggle
                        HStack {
                            Toggle("Unread Only", isOn: $showUnreadOnly)
                                .toggleStyle(SwitchToggleStyle(tint: .blue))

                            Spacer()

                            if !notificationService.alerts.isEmpty {
                                Button(action: {
                                    notificationService.markAllAsRead()
                                }) {
                                    Text("Mark All Read")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .padding()
                        .background(Color.cardBackground)
                        .cornerRadius(10)

                        // Alerts List
                        ForEach(filteredAlerts) { alert in
                            AlertCard(alert: alert)
                        }
                    }
                    .padding()
                }
            }
        }
        .background(Color.appBackground)
        .navigationTitle("Alerts")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        notificationService.markAllAsRead()
                    }) {
                        Label("Mark All as Read", systemImage: "checkmark.circle")
                    }

                    Button(role: .destructive, action: {
                        notificationService.clearAllAlerts()
                    }) {
                        Label("Clear All", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
    }

    private var filteredAlerts: [Alert] {
        if showUnreadOnly {
            return notificationService.alerts.filter { !$0.read }
        }
        return notificationService.alerts
    }
}

struct AlertCard: View {
    @StateObject private var notificationService = NotificationService.shared
    let alert: Alert

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                // Icon
                Image(systemName: alert.type.icon)
                    .font(.title2)
                    .foregroundColor(priorityColor)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 8) {
                    // Header
                    HStack {
                        if let ticker = alert.ticker {
                            Text(ticker)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(4)
                        }

                        Text(alert.type.rawValue.capitalized)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()

                        if !alert.read {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 8, height: 8)
                        }
                    }

                    // Message
                    Text(alert.message)
                        .font(.subheadline)
                        .foregroundColor(.primary)

                    // Footer
                    HStack {
                        Text(alert.timeAgo)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()

                        if alert.priority == .high || alert.priority == .critical {
                            Text(alert.priority.displayName)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(priorityColor)
                        }
                    }
                }
            }
        }
        .padding()
        .background(alert.read ? Color.cardBackground : Color.cardBackground.opacity(0.8))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(alert.read ? Color.clear : Color.blue.opacity(0.3), lineWidth: 1)
        )
        .onTapGesture {
            if !alert.read {
                notificationService.markAsRead(id: alert.id)
            }
        }
        .contextMenu {
            if !alert.read {
                Button(action: {
                    notificationService.markAsRead(id: alert.id)
                }) {
                    Label("Mark as Read", systemImage: "checkmark")
                }
            }

            Button(role: .destructive, action: {
                notificationService.deleteAlert(id: alert.id)
            }) {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private var priorityColor: Color {
        switch alert.priority {
        case .critical:
            return .red
        case .high:
            return .orange
        case .normal:
            return .blue
        case .low:
            return .gray
        }
    }
}

struct EmptyAlertsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "bell.slash")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("No Alerts")
                .font(.headline)

            Text("You'll see notifications about price changes, news, and AI suggestions here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

#Preview {
    NavigationView {
        AlertsView()
    }
}
