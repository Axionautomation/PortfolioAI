//
//  PortfolioAIApp.swift
//  PortfolioAI
//
//  Created by Henry Bowman on 11/22/25.
//

import SwiftUI
import CoreData

@main
struct PortfolioAIApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var authService = AuthService.shared

    var body: some Scene {
        WindowGroup {
            if authService.isAuthenticated {
                MainTabView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
            } else {
                AuthView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
            }
        }
    }
}
