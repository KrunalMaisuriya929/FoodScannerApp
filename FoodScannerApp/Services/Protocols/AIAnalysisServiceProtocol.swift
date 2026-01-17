//
//  AIAnalysisServiceProtocol.swift
//  FoodScannerApp
//
//  Created by Krunal on 18/12/25.
//

import Foundation
import UIKit
import VisionKit

protocol AIAnalysisServiceProtocol {
    func analyzeFood(request: AnalysisRequest) async throws -> (ingredients : [String], healthScore: HealthScore)

}
