//
//  ScanResult.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation

struct ScanResult {
    let image: Data
    let extractedText: String
    let confidence: Float
}

struct AnalysisRequest {
    let scannedText: String
    let imageData: Data?
    let nutritionData: NutritionData?
}
