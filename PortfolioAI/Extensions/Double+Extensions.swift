//
//  Double+Extensions.swift
//  PortfolioAI
//
//  Created by PortfolioAI on 11/22/25.
//

import Foundation

extension Double {
    var asCurrency: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: self)) ?? "$0.00"
    }

    var asPercentage: String {
        String(format: "%.2f%%", self)
    }

    var asCompactCurrency: String {
        let absValue = abs(self)
        let sign = self < 0 ? "-" : ""

        if absValue >= 1_000_000_000 {
            return "\(sign)$\(String(format: "%.2f", absValue / 1_000_000_000))B"
        } else if absValue >= 1_000_000 {
            return "\(sign)$\(String(format: "%.2f", absValue / 1_000_000))M"
        } else if absValue >= 1_000 {
            return "\(sign)$\(String(format: "%.2f", absValue / 1_000))K"
        } else {
            return self.asCurrency
        }
    }
}
