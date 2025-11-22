//
//  AIAssistantView.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import SwiftUI

struct AIAssistantView: View {
    @StateObject private var portfolioService = PortfolioService.shared
    @StateObject private var authService = AuthService.shared

    @State private var messages: [ChatMessage] = []
    @State private var inputText = ""
    @State private var isTyping = false
    @State private var showSuggestions = true

    var body: some View {
        VStack(spacing: 0) {
            // Messages List
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 16) {
                        // Welcome Message
                        if messages.isEmpty && showSuggestions {
                            WelcomeView()
                                .transition(.opacity)
                        }

                        // Chat Messages
                        ForEach(messages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                        }

                        // Typing Indicator
                        if isTyping {
                            TypingIndicator()
                                .id("typing")
                        }
                    }
                    .padding()
                }
                .background(Color.appBackground)
                .onChange(of: messages.count) { _, _ in
                    withAnimation {
                        if let lastMessage = messages.last {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: isTyping) { _, newValue in
                    if newValue {
                        withAnimation {
                            proxy.scrollTo("typing", anchor: .bottom)
                        }
                    }
                }
            }

            // Input Bar
            InputBar(
                text: $inputText,
                isTyping: $isTyping,
                onSend: sendMessage
            )
        }
        .navigationTitle("AI Assistant")
        .onAppear {
            if messages.isEmpty {
                addSystemMessage("Hello! I'm your AI trading assistant. Ask me about your portfolio, market trends, or get personalized trading suggestions.")
            }
        }
    }

    private func sendMessage() {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        let userMessage = ChatMessage(content: inputText, isUser: true)
        messages.append(userMessage)

        let query = inputText
        inputText = ""
        showSuggestions = false
        isTyping = true

        Task {
            await getAIResponse(for: query)
        }
    }

    @MainActor
    private func getAIResponse(for query: String) async {
        guard let portfolio = portfolioService.portfolio,
              let user = authService.currentUser else {
            addSystemMessage("Please sign in to use the AI assistant.")
            isTyping = false
            return
        }

        do {
            let context = ChatContext(
                portfolio: portfolio,
                userPreferences: user.preferences,
                recentNews: []
            )

            let response = try await AIService.shared.chat(message: query, context: context)
            addSystemMessage(response)
        } catch {
            addSystemMessage("Sorry, I encountered an error. Please try again.")
        }

        isTyping = false
    }

    private func addSystemMessage(_ content: String) {
        let message = ChatMessage(content: content, isUser: false)
        messages.append(message)
    }
}

struct WelcomeView: View {
    let suggestions = [
        "Analyze my portfolio",
        "Should I buy AAPL?",
        "What's the market trend?",
        "Show me top performers"
    ]

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)

                Text("AI Trading Assistant")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Get personalized insights and recommendations")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Try asking:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                ForEach(suggestions, id: \.self) { suggestion in
                    SuggestionChip(text: suggestion)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
    }
}

struct SuggestionChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.cardBackground)
            .cornerRadius(20)
    }
}

struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.isUser {
                Spacer(minLength: 50)
            }

            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.body)
                    .foregroundColor(message.isUser ? .white : .primary)
                    .padding(12)
                    .background(message.isUser ? Color.blue : Color.cardBackground)
                    .cornerRadius(16)

                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            if !message.isUser {
                Spacer(minLength: 50)
            }
        }
    }
}

struct TypingIndicator: View {
    @State private var animationAmount = 0.0

    var body: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.gray)
                        .frame(width: 8, height: 8)
                        .scaleEffect(animationAmount == Double(index) ? 1.3 : 1.0)
                        .animation(
                            .easeInOut(duration: 0.6)
                                .repeatForever()
                                .delay(Double(index) * 0.2),
                            value: animationAmount
                        )
                }
            }
            .padding(12)
            .background(Color.cardBackground)
            .cornerRadius(16)

            Spacer(minLength: 50)
        }
        .onAppear {
            animationAmount = 1.0
        }
    }
}

struct InputBar: View {
    @Binding var text: String
    @Binding var isTyping: Bool
    let onSend: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            TextField("Ask me anything...", text: $text)
                .textFieldStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.cardBackground)
                .cornerRadius(24)
                .disabled(isTyping)

            Button(action: onSend) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(text.isEmpty || isTyping ? .gray : .blue)
            }
            .disabled(text.isEmpty || isTyping)
        }
        .padding()
        .background(Color.appBackground)
    }
}

#Preview {
    NavigationView {
        AIAssistantView()
    }
}
