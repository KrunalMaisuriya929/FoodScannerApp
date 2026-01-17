//
//  HealthScore.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation

struct HealthScore : Codable {
    let overallScore: Int
    let category: ScoreCategory
    let positives: [String]
    let concerns: [String]
    let explanation: String
    
    enum ScoreCategory: String, Codable, CaseIterable {
        case excellent = "Excellent"
        case good = "Good"
        case moderate = "Moderate"
        case poor = "Poor"
        case veryPoor = "Very Poor"
        
        var ColorName : String {
            switch self {
            case .excellent:
                return "green"
            case .good:
                return "mint"
            case .moderate:
                return "yellow"
            case .poor:
                return "orange"
            case .veryPoor:
                return "red"
            }
        }
        
        var emoji: String {
            switch self {
            case .excellent: return "🌟"
            case .good: return "✅"
            case .moderate: return "⚠️"
            case .poor: return "⚠️"
            case .veryPoor: return "❌"
            }
        }
        
        static func from(score: Int) -> ScoreCategory {
            switch score {
            case 80...100: return .excellent
            case 60..<80: return .good
            case 40..<60: return .moderate
            case 20..<40: return .poor
            default: return .veryPoor
            }
        }
    }
}
