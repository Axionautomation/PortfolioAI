//
//  AuthService.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation
import Combine

class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var currentUser: User?
    @Published var isAuthenticated = false

    private init() {
        loadUser()
    }

    // Sign up new user
    func signUp(email: String, password: String) async throws -> User {
        // In a real app, this would call a backend API
        // For demo purposes, we'll create a user locally

        guard !email.isEmpty, !password.isEmpty else {
            throw AuthError.invalidCredentials
        }

        guard email.contains("@") else {
            throw AuthError.invalidEmail
        }

        guard password.count >= 6 else {
            throw AuthError.weakPassword
        }

        let user = User(email: email)

        // Save user locally
        saveUser(user)

        await MainActor.run {
            self.currentUser = user
            self.isAuthenticated = true
        }

        // Initialize default portfolio
        let portfolio = Portfolio(userId: user.id, cash: 10000.0)
        PortfolioService.shared.savePortfolio(portfolio)

        return user
    }

    // Sign in existing user
    func signIn(email: String, password: String) async throws -> User {
        // In a real app, this would authenticate with a backend
        // For demo purposes, we'll load the local user

        guard !email.isEmpty, !password.isEmpty else {
            throw AuthError.invalidCredentials
        }

        // Load saved user or create new one
        if let savedUser = loadUser() {
            await MainActor.run {
                self.currentUser = savedUser
                self.isAuthenticated = true
            }
            return savedUser
        } else {
            // Create new user if none exists
            return try await signUp(email: email, password: password)
        }
    }

    // Sign out
    func signOut() {
        currentUser = nil
        isAuthenticated = false
    }

    // Update user preferences
    func updatePreferences(_ preferences: UserPreferences) {
        guard var user = currentUser else { return }
        user.preferences = preferences
        currentUser = user
        saveUser(user)
    }

    // Save user to UserDefaults
    private func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: UserDefaultsKeys.currentUser)
        }
    }

    // Load user from UserDefaults
    @discardableResult
    private func loadUser() -> User? {
        guard let data = UserDefaults.standard.data(forKey: UserDefaultsKeys.currentUser),
              let user = try? JSONDecoder().decode(User.self, from: data) else {
            return nil
        }

        currentUser = user
        isAuthenticated = true
        return user
    }
}

enum AuthError: Error, LocalizedError {
    case invalidCredentials
    case invalidEmail
    case weakPassword
    case userNotFound
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid email or password"
        case .invalidEmail:
            return "Please enter a valid email address"
        case .weakPassword:
            return "Password must be at least 6 characters"
        case .userNotFound:
            return "User not found"
        case .networkError:
            return "Network error. Please try again."
        }
    }
}
