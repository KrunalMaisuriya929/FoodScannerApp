//
//  NutritionData.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation

struct NutritionData: Codable {
    let servingSize : String?
    let calories: Double?
    let protein: Double?
    let carbohydrates: Double?
    let fat: Double?
    let fiber: Double?
    let sugar: Double?
    let sodium: Double?
    
    var isComplete: Bool {
        calories != nil && protein != nil && carbohydrates != nil && fat != nil
    }
    
    static var empty: NutritionData {
        NutritionData(servingSize: nil, calories: nil, protein: nil, carbohydrates: nil, fat: nil, fiber: nil, sugar: nil, sodium: nil)
       }
    
}
