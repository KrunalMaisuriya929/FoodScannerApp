//
//  ScannerViewModel.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation
import SwiftUI

@MainActor
class ScannerViewModel: ObservableObject {
    @Published var isProcessing = false
    @Published var scanResult: ScanResult?
    @Published var errorMessage: String?
    
    private let ocrService: OCRServiceProtocol
    
    init(ocrService: OCRServiceProtocol = OCRService()){
        self.ocrService = ocrService
    }
    
    func processImage(_ image: UIImage) async {
        isProcessing = true
        errorMessage = nil
        scanResult = nil
        
        do {
            let extractedText = try await ocrService.extractText(from: image)
            
            guard !extractedText.trimmingCharacters(in: .whitespaces).isEmpty else {
                errorMessage = "No text found in image. Please try another image."
                isProcessing = false
                return
            }
            
            let imageData = image.jpegData(compressionQuality: 0.7) ?? Data()
            
            scanResult = ScanResult(
                image: imageData,
                extractedText: extractedText,
                confidence: 0.85
            )
        } catch AppError.noTextFound {
            errorMessage = "No text detected. Make sure the label is clear and well-lit."
        } catch {
            errorMessage = "Failed to scan: \(error.localizedDescription)"
        }
        
        isProcessing = false
    }
    
    func reset() {
        scanResult = nil
        errorMessage = nil
        isProcessing = false
    }
    
}
