//
//  LocalAIAnalysisService.swift
//  FoodScannerApp
//
//  Created by Krunal on 18/12/25.
//

import Foundation
import VisionKit

class LocalAIAnalysisService: AIAnalysisServiceProtocol {
    
    func analyzeFood(request: AnalysisRequest) async throws -> (ingredients: [String], healthScore: HealthScore) {
        
        try await Task.sleep(nanoseconds: 1_500_000_000)
        
        let ingredients = parseIngredients(from: request.scannedText)
        let healthScore = calculateHealthScore(ingredients: ingredients, nutrition: request.nutritionData, scannedText: request.scannedText)
        
        return(ingredients, healthScore)
        
    }
    
    
    private func parseIngredients(from text: String) -> [String] {
        let lowercased = text.lowercased()
        
        var ingredientsText = ""
        
        if let range = lowercased.range(of: "ingredients:") {
            ingredientsText = String(text[range.upperBound...])
        } else if let range = lowercased.range(of: "ingredients ") {
            ingredientsText = String(text[range.upperBound])
        } else {
            ingredientsText = text
        }
        
        if let stopRange = ingredientsText.lowercased().range(of: "Nutrition") {
            ingredientsText = String(ingredientsText[..<stopRange.lowerBound])
        }
        
        let separators = CharacterSet(charactersIn: ",;.\n()")
        let ingredients = ingredientsText
            .components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && $0.count > 2 && $0.count < 50 }
            .filter { !$0.contains("*") && !$0.contains("©") }
            .prefix(15)
        
        return Array(ingredients)
    }
    
    
    private func calculateHealthScore(ingredients: [String], nutrition: NutritionData?, scannedText: String) -> HealthScore {
        
        var score = 50
        var positives : [String] = []
        var concerns : [String] = []
        
        let text = scannedText.lowercased()
        
        let harmfulIngredients = [
            "high fructose corn syrup": 15,
            "corn syrup": 12,
            "hydrogenated": 15,
            "partially hydrogenated": 15,
            "artificial flavor": 8,
            "artificial color": 8,
            "msg": 10,
            "monosodium glutamate": 10,
            "aspartame": 8,
            "sucralose": 5,
            "sodium benzoate": 5,
            "tbhq": 8
        ]
        
        let beneficialIngredients = [
            "whole grain": 8,
            "whole wheat": 8,
            "organic": 5,
            "natural": 3,
            "fiber": 5,
            "protein": 5,
            "vitamin": 3,
            "mineral": 3
        ]
        
        for(ingredients, penalty) in harmfulIngredients {
            if text.contains(ingredients) {
                score -= penalty
                concerns.append("Contains \(ingredients)")
            }
        }
        
        for(ingredients, bonus) in beneficialIngredients {
            if text.contains(ingredients) {
                score += bonus
                positives.append("Contains \(ingredients)")
            }
        }
        
        if let nutrition = nutrition {
            if let sugar = nutrition.sugar {
                switch sugar {
                case 0..<5:
                    score += 5
                    positives.append("Low Sugar Content")
                case 15..<25:
                    score -= 8
                    concerns.append("High sugar (\(Int(sugar))g")
                case 25...:
                    score -= 15
                    concerns.append("Very high sugar (\(Int(sugar))g")
                default:
                    break
                }
            }
            
            if let sodium = nutrition.sodium {
                switch sodium {
                case 0..<140:
                    score += 5
                    positives.append("Low Sodium")
                case 500..<800:
                    score -= 8
                    positives.append("High Sodium (\(Int(sodium))mg")
                case 800...:
                    score -= 12
                    concerns.append("Very High sodium (\(Int(sodium))mg")
                default:
                    break
                }
            }
            
            if let fiber = nutrition.fiber, fiber >= 3 {
                score += 8
                positives.append("Good fiber content (\(Int(fiber))g)")
            }
            
            if let protein = nutrition.protein, protein >= 5 {
                score += 5
                positives.append("Good protein contain (\(Int(protein))g)")
            }
            
            if let fat = nutrition.fat, fat > 20 {
                score -= 5
                concerns.append("High fat content")
            }
            
            if let calories = nutrition.calories {
                if calories < 100 {
                    score += 3
                    positives.append("Low calorie")
                } else if calories > 400 {
                    score -= 5
                }
            }
        }
        
        if ingredients.count > 20 {
            score -= 5
            concerns.append("Many Processed ingredients")
        } else if ingredients.count < 5 {
            score += 5
            positives.append("Simple ingredient list")
        }
        
        score = max(0, min(100, score))
        
        let category = HealthScore.ScoreCategory.from(score: score)
        let explanation = generateExplanation(score: score, category: category, positives: positives, concerns: concerns)
        
        return HealthScore(
            overallScore: score,
            category: category,
            positives: positives,
            concerns: concerns,
            explanation: explanation)
    }
    
    private func generateExplanation(score: Int, category: HealthScore.ScoreCategory, positives: [String], concerns: [String]) -> String {
            var parts: [String] = []
            
            parts.append("This food scores \(score)/100, rated as \(category.rawValue).")
            
            if !positives.isEmpty {
                parts.append("Positive aspects: \(positives.prefix(3).joined(separator: ", ")).")
            }
            
            if !concerns.isEmpty {
                parts.append("Concerns: \(concerns.prefix(3).joined(separator: ", ")).")
            }
            
            // Add recommendation
            switch category {
            case .excellent:
                parts.append("This is a great choice for regular consumption.")
            case .good:
                parts.append("This is a good option for most diets.")
            case .moderate:
                parts.append("Consume in moderation as part of a balanced diet.")
            case .poor:
                parts.append("Consider limiting consumption of this product.")
            case .veryPoor:
                parts.append("This should be an occasional treat, not a regular choice.")
            }
            
            return parts.joined(separator: " ")
        }
    
}
