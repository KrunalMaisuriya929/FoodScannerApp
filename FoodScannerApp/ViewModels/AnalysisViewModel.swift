//
//  AnalysisViewModel.swift
//  FoodScannerApp
//
//  Created by Krunal on 15/12/25.
//

import SwiftUI
import Foundation

class AnalysisViewModel: ObservableObject {
    
    @Published var isAnalyzing = false
    @Published var currentItem : FoodItem?
    @Published var errorMessage : String?
    @Published var showSaveConfirmation = false
    
    private let aiService : AIAnalysisServiceProtocol
    private let storageService: StorageServiceProtocol
    
    init(aiService: AIAnalysisServiceProtocol = LocalAIAnalysisService(),
         storageService: StorageServiceProtocol = LocalStorageService()) {
        self.aiService = aiService
        self.storageService = storageService
    }
    
    func analyze(scanResult: ScanResult) async {
        isAnalyzing = true
        errorMessage = nil
        currentItem = nil
        
        do {
            let nutritionData = parseNutritionData(from: scanResult.extractedText)
            
            let request = AnalysisRequest(
                scannedText: scanResult.extractedText,
                imageData: scanResult.image,
                nutritionData: nutritionData
            )
            
            let (ingredients, healthScore) = try await aiService.analyzeFood(request: request)
            
            let productName = extractProductName(from: scanResult.extractedText)
            
            currentItem = FoodItem(
                name: productName,
                imageData: scanResult.image,
                scannedText: scanResult.extractedText,
                nutritionData: nutritionData,
                ingredients: ingredients,
                healthScore: healthScore
            )
            
        } catch {
            errorMessage = "Analysis failed: \(error.localizedDescription)"
        }
        
        isAnalyzing = false
    }
    
    func saveCurrentItem() async {
        guard let item = currentItem else { return }
        
        do {
            try await storageService.save(item)
            showSaveConfirmation = true
            
            try await Task.sleep(nanoseconds: 2_000_000_000)
            showSaveConfirmation = false
        } catch {
            errorMessage = "Failed to save: \(error.localizedDescription)"
        }
    }
    
    func reset() {
        currentItem = nil
        errorMessage = nil
        isAnalyzing = false
        showSaveConfirmation = false
    }
    
    private func parseNutritionData(from text: String) -> NutritionData {
        let lines = text.components(separatedBy: .newlines)
        var nutrition = NutritionData.empty
        
        for line in lines {
            let lower = line.lowercased()
            
            if lower.contains("calories") || lower.contains("energy") {
                nutrition = NutritionData(
                    servingSize: nutrition.servingSize,
                    calories: extractNumber(from: line),
                    protein: nutrition.protein,
                    carbohydrates: nutrition.carbohydrates,
                    fat: nutrition.fat,
                    fiber: nutrition.fiber,
                    sugar: nutrition.sugar,
                    sodium: nutrition.sodium
                )
            } else if lower.contains("protein") {
                nutrition = NutritionData(
                    servingSize: nutrition.servingSize,
                    calories: nutrition.calories,
                    protein: extractNumber(from: line),
                    carbohydrates: nutrition.carbohydrates,
                    fat: nutrition.fat,
                    fiber: nutrition.fiber,
                    sugar: nutrition.sugar,
                    sodium: nutrition.sodium
                )
            } else if lower.contains("carb") {
                nutrition = NutritionData(
                    servingSize: nutrition.servingSize,
                    calories: nutrition.calories,
                    protein: nutrition.protein,
                    carbohydrates: extractNumber(from: line),
                    fat: nutrition.fat,
                    fiber: nutrition.fiber,
                    sugar: nutrition.sugar,
                    sodium: nutrition.sodium
                )
            } else if lower.contains("fat") && !lower.contains("sat") {
                nutrition = NutritionData(
                    servingSize: nutrition.servingSize,
                    calories: nutrition.calories,
                    protein: nutrition.protein,
                    carbohydrates: nutrition.carbohydrates,
                    fat: extractNumber(from: line),
                    fiber: nutrition.fiber,
                    sugar: nutrition.sugar,
                    sodium: nutrition.sodium
                )
            } else if lower.contains("fiber") || lower.contains("fibre") {
                nutrition = NutritionData(
                    servingSize: nutrition.servingSize,
                    calories: nutrition.calories,
                    protein: nutrition.protein,
                    carbohydrates: nutrition.carbohydrates,
                    fat: nutrition.fat,
                    fiber: extractNumber(from: line),
                    sugar: nutrition.sugar,
                    sodium: nutrition.sodium
                )
            } else if lower.contains("sugar") {
                nutrition = NutritionData(
                    servingSize: nutrition.servingSize,
                    calories: nutrition.calories,
                    protein: nutrition.protein,
                    carbohydrates: nutrition.carbohydrates,
                    fat: nutrition.fat,
                    fiber: nutrition.fiber,
                    sugar: extractNumber(from: line),
                    sodium: nutrition.sodium
                )
            } else if lower.contains("sodium") {
                nutrition = NutritionData(
                    servingSize: nutrition.servingSize,
                    calories: nutrition.calories,
                    protein: nutrition.protein,
                    carbohydrates: nutrition.carbohydrates,
                    fat: nutrition.fat,
                    fiber: nutrition.fiber,
                    sugar: nutrition.sugar,
                    sodium: extractNumber(from: line)
                )
            }
        }
        
        return nutrition
    }
    
    private func extractNumber(from text: String) -> Double? {
        let numbers = text.components(separatedBy: CharacterSet.decimalDigits.inverted)
        let joined = numbers.joined()
        return Double(joined)
    }
    
    private func extractProductName(from text: String) -> String {
        let lines = text.components(separatedBy: .newlines)
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            let lower = trimmed.lowercased()
            if lower.contains("nutrition") || lower.contains("ingredients") ||
                lower.contains("serving") || lower.contains("calories") {
                continue
            }
            
            if trimmed.count >= 3 && trimmed.count <= 60 {
                return trimmed
            }
        }
        
        return "Unknown Product"
    }
    
}
