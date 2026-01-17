//
//  OCRServiceProtocol.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation
import UIKit


protocol OCRServiceProtocol {
    func extractText(from image: UIImage) async throws -> String
}
