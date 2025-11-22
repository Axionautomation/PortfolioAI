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

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
