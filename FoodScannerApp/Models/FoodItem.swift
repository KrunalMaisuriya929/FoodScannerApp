//
//  FoodItem.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation

struct FoodItem: Identifiable, Codable {
    let id: UUID
    let name : String
    let imageData : Data?
    let scannedText: String
    let nutritionData: NutritionData
    let ingredients: [String]
    let healthScore: HealthScore
    let timestamp: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        imageData: Data? = nil,
        scannedText: String,
        nutritionData: NutritionData,
        ingredients: [String],
        healthScore: HealthScore,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.imageData = imageData
        self.scannedText = scannedText
        self.nutritionData = nutritionData
        self.ingredients = ingredients
        self.healthScore = healthScore
        self.timestamp = timestamp
    }
    
}
