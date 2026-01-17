//
//  AppError.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation

enum AppError: LocalizedError {
    case ocrFailed
    case analysisTimeout
    case invalidData
    case storageError
    case noTextFound
    case imageProcessingFailed
    
    var errorDescription: String? {
        switch self {
        case .ocrFailed:
            return "Failed to extract text from image"
        case .analysisTimeout:
            return "AI analysis took too long"
        case .invalidData:
            return "Unable to parse food information"
        case .storageError:
            return "Failed to save data locally"
        case .noTextFound:
            return "No text found in the image"
        case .imageProcessingFailed:
            return "Failed to process the image"
        }
    }
}
