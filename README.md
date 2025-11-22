# PortfolioAI - AI-Powered Stock Trading iOS App

A comprehensive iOS application built with SwiftUI that provides AI-powered stock market insights, personalized trading suggestions, and real-time portfolio tracking.

## Features

### 📊 Portfolio Management
- Track your stock holdings with real-time price updates
- Monitor profit/loss and returns for individual holdings
- View overall portfolio performance and diversification
- Add/edit/remove holdings with ease

### 📰 Smart News Feed
- Aggregated news from multiple financial sources
- AI-powered article summaries for quick scanning
- Sentiment analysis (Bullish/Bearish/Neutral)
- Filter by portfolio holdings, watchlist, or sentiment
- Related stock ticker tagging

### ⭐ Watchlist
- Track stocks you're interested in
- Set custom price alerts
- Add personal notes for each stock
- Real-time price and change monitoring

### 🔔 Alert Center
- Price alerts for target prices
- Breaking news notifications
- AI-generated trading suggestions
- Technical indicator alerts
- Customizable alert priorities and quiet hours

### 🤖 AI Trading Assistant
- Natural language chat interface
- Personalized trading recommendations
- Portfolio analysis and optimization suggestions
- Market trend insights
- Context-aware responses based on your holdings and preferences

### ⚙️ Customizable Settings
- Investment preferences (risk tolerance, investment horizon, trading style)
- Notification preferences
- Alert frequency settings
- Privacy and data management

## Architecture

### Tech Stack
- **Framework**: SwiftUI
- **Data Persistence**: Core Data + UserDefaults
- **Networking**: URLSession with async/await
- **Architecture Pattern**: MVVM (Model-View-ViewModel)
- **State Management**: Combine + ObservableObject

### Project Structure
```
PortfolioAI/
├── Models/              # Data models
│   ├── User.swift
│   ├── Portfolio.swift
│   ├── Stock.swift
│   ├── NewsArticle.swift
│   ├── Alert.swift
│   └── TradingSuggestion.swift
├── Views/               # SwiftUI views
│   ├── AuthView.swift
│   ├── MainTabView.swift
│   ├── DashboardView.swift
│   ├── PortfolioView.swift
│   ├── WatchlistView.swift
│   ├── NewsFeedView.swift
│   ├── AlertsView.swift
│   ├── AIAssistantView.swift
│   └── SettingsView.swift
├── ViewModels/          # View models (if needed)
├── Services/            # Business logic & API calls
│   ├── APIService.swift
│   ├── AuthService.swift
│   ├── StockDataService.swift
│   ├── NewsService.swift
│   ├── AIService.swift
│   ├── PortfolioService.swift
│   └── NotificationService.swift
├── Utilities/           # Helper classes and constants
│   └── Constants.swift
└── Extensions/          # Swift extensions
    ├── Color+Extensions.swift
    └── Double+Extensions.swift
```

## API Integration

The app integrates with multiple financial data APIs:

### Stock Market Data
- **Finnhub**: Real-time quotes, company news
- **Polygon.io**: Market data and historical prices
- **Alpha Vantage**: Technical indicators

### News Aggregation
- **NewsAPI**: General market news
- **Finnhub**: Company-specific news

### AI Services
- **Anthropic Claude**: AI analysis, chat, and recommendations

## Setup Instructions

### Prerequisites
- Xcode 15.0 or later
- iOS 17.0 or later
- Swift 5.9 or later

### API Keys Required
Before running the app, you need to obtain free API keys from:

1. **Finnhub** (https://finnhub.io/)
2. **Polygon.io** (https://polygon.io/)
3. **Alpha Vantage** (https://www.alphavantage.co/)
4. **NewsAPI** (https://newsapi.org/)
5. **Anthropic Claude** (https://www.anthropic.com/)

### Configuration

1. Open `PortfolioAI/Utilities/Constants.swift`
2. Replace the placeholder API keys with your actual keys:

```swift
struct APIKeys {
    static let polygonIO = "YOUR_POLYGON_API_KEY"
    static let finnhub = "YOUR_FINNHUB_API_KEY"
    static let alphaVantage = "YOUR_ALPHA_VANTAGE_API_KEY"
    static let newsAPI = "YOUR_NEWS_API_KEY"
    static let anthropicClaude = "YOUR_ANTHROPIC_API_KEY"
}
```

### Building and Running

1. Open `PortfolioAI.xcodeproj` in Xcode
2. Select your target device or simulator
3. Press `Cmd + R` to build and run

## Usage

### First Launch
1. Create an account with your email and password
2. Set your investment preferences (risk tolerance, trading style, etc.)
3. Add your portfolio holdings or stocks to your watchlist

### Daily Workflow
1. **Dashboard**: View your portfolio summary and AI insights
2. **Portfolio**: Track your holdings and performance
3. **Watchlist**: Monitor stocks you're interested in
4. **News**: Stay updated with relevant market news
5. **AI Assistant**: Ask questions and get personalized advice
6. **Alerts**: Check important notifications

## Features in Detail

### AI-Powered Insights
The AI assistant uses Claude to provide:
- Personalized trading suggestions based on your risk profile
- Portfolio analysis and diversification recommendations
- News summarization and sentiment analysis
- Natural language answers to market questions

### Real-Time Updates
- Stock prices refresh automatically
- News feed updates every 15-30 minutes
- Instant notifications for price alerts
- Live chat responses from AI assistant

### Privacy & Security
- Local data storage using Core Data
- No sensitive data sent to servers (except API calls)
- Encrypted portfolio information
- User-controlled data export and deletion

## Limitations & Disclaimers

⚠️ **Important Notice**

- This app is for **educational purposes only**
- **Not financial advice** - all suggestions are AI-generated and should not be considered professional financial advice
- Always consult with a qualified financial advisor before making investment decisions
- Past performance does not guarantee future results
- All investments involve risk, including the loss of principal

### Free Tier Limitations
- API rate limits apply (see respective API documentation)
- Some features may have daily query limits
- Real-time data may be delayed by 15 minutes on free tiers

## Development

### Adding New Features
1. Create models in `Models/`
2. Add services in `Services/`
3. Create views in `Views/`
4. Update navigation in `MainTabView.swift`

### Testing
- Unit tests can be added in the `PortfolioAITests` target
- UI tests in `PortfolioAIUITests` target

## Troubleshooting

### Common Issues

**API Errors**: Make sure you've added valid API keys in `Constants.swift`

**Build Errors**: Clean build folder (Cmd + Shift + K) and rebuild

**Data Not Loading**: Check your internet connection and API rate limits

**Notifications Not Working**: Enable notifications in iOS Settings

## Future Enhancements

- [ ] Backtesting feature for AI suggestions
- [ ] Paper trading mode
- [ ] Social features and community insights
- [ ] Advanced charting and technical analysis
- [ ] Multi-asset support (crypto, forex)
- [ ] Apple Watch companion app
- [ ] Widgets for iOS home screen

## License

This project is provided as-is for educational purposes.

## Support

For issues or questions, please check the documentation or create an issue in the repository.

---

**Built with ❤️ using SwiftUI and Claude AI**
