//
//  NotificationService.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation
import UserNotifications
import Combine

class NotificationService: ObservableObject {
    static let shared = NotificationService()

    @Published var alerts: [Alert] = []
    @Published var unreadCount: Int = 0

    private init() {
        loadAlerts()
        requestNotificationPermission()
    }

    // Request notification permission
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Error requesting notification permission: \(error)")
            }
        }
    }

    // Create new alert
    func createAlert(
        userId: UUID,
        type: NotificationType,
        ticker: String? = nil,
        message: String,
        priority: AlertPriority = .normal
    ) {
        let alert = Alert(
            userId: userId,
            type: type,
            ticker: ticker,
            message: message,
            priority: priority
        )

        alerts.insert(alert, at: 0)
        updateUnreadCount()
        saveAlerts()

        // Send local notification
        if priority == .high || priority == .critical {
            sendLocalNotification(alert: alert)
        }
    }

    // Send local notification
    private func sendLocalNotification(alert: Alert) {
        let content = UNMutableNotificationContent()
        content.title = alert.ticker ?? "Portfolio Alert"
        content.body = alert.message
        content.sound = .default

        switch alert.priority {
        case .critical:
            content.interruptionLevel = .critical
        case .high:
            content.interruptionLevel = .timeSensitive
        default:
            content.interruptionLevel = .active
        }

        let request = UNNotificationRequest(
            identifier: alert.id.uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error sending notification: \(error)")
            }
        }
    }

    // Mark alert as read
    func markAsRead(id: UUID) {
        guard let index = alerts.firstIndex(where: { $0.id == id }) else { return }
        alerts[index].read = true
        updateUnreadCount()
        saveAlerts()
    }

    // Mark all as read
    func markAllAsRead() {
        for index in alerts.indices {
            alerts[index].read = true
        }
        updateUnreadCount()
        saveAlerts()
    }

    // Delete alert
    func deleteAlert(id: UUID) {
        alerts.removeAll { $0.id == id }
        updateUnreadCount()
        saveAlerts()
    }

    // Clear all alerts
    func clearAllAlerts() {
        alerts.removeAll()
        updateUnreadCount()
        saveAlerts()
    }

    // Update unread count
    private func updateUnreadCount() {
        unreadCount = alerts.filter { !$0.read }.count
    }

    // Save alerts to UserDefaults
    private func saveAlerts() {
        if let encoded = try? JSONEncoder().encode(alerts) {
            UserDefaults.standard.set(encoded, forKey: UserDefaultsKeys.alerts)
        }
    }

    // Load alerts from UserDefaults
    private func loadAlerts() {
        guard let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.alerts),
              let alerts = try? JSONDecoder().decode([Alert].self, from: data) else {
            return
        }
        self.alerts = alerts
        updateUnreadCount()
    }

    // Monitor price alerts
    func checkPriceAlerts(stocks: [Stock], watchlist: [WatchlistItem], userId: UUID) {
        for stock in stocks {
            for item in watchlist where item.ticker == stock.ticker {
                for alert in item.alerts where alert.enabled && alert.type == .price {
                    checkPriceCondition(stock: stock, condition: alert.condition, userId: userId)
                }
            }
        }
    }

    private func checkPriceCondition(stock: Stock, condition: AlertCondition, userId: UUID) {
        if let targetPrice = condition.targetPrice,
           abs(stock.currentPrice - targetPrice) < 0.01 {
            createAlert(
                userId: userId,
                type: .price,
                ticker: stock.ticker,
                message: "\(stock.ticker) has reached target price $\(String(format: "%.2f", targetPrice))",
                priority: .high
            )
        }

        if let priceAbove = condition.priceAbove,
           stock.currentPrice > priceAbove {
            createAlert(
                userId: userId,
                type: .price,
                ticker: stock.ticker,
                message: "\(stock.ticker) is now above $\(String(format: "%.2f", priceAbove))",
                priority: .high
            )
        }

        if let priceBelow = condition.priceBelow,
           stock.currentPrice < priceBelow {
            createAlert(
                userId: userId,
                type: .price,
                ticker: stock.ticker,
                message: "\(stock.ticker) has dropped below $\(String(format: "%.2f", priceBelow))",
                priority: .high
            )
        }
    }
}
