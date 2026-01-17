//
//  HistoryRowView.swift
//  FoodScannerApp
//
//  Created by Krunal on 15/12/25.
//

import SwiftUI

struct HistoryRowView: View {
    
    let item : FoodItem
    
    var body: some View {
        HStack(spacing: 15){
            if let imageData = item.imageData, let image = UIImage(data: imageData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            
            VStack{
                Text(item.name)
                    .font(.headline)
                
                Text(item.timestamp, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack{
                Text("\(item.healthScore.overallScore)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(Color(item.healthScore.category.ColorName))
            
                Text(item.healthScore.category.rawValue)
                    .font(.caption2)
            }
        }
        .padding(.vertical, 5)
    }
}

//#Preview {
//    HistoryRowView(item: FoodItem(name: "", scannedText: "", nutritionData: NutritionData(servingSize: "", calories: 1.1, protein: 1.1, carbohydrates: 1.1, fat: 2.2, fiber: 3.3, sugar: 4.4, sodium: 5.5), ingredients: [""], healthScore: HealthScore(overallScore: 34, category: HealthScore.ScoreCategory.RawValue, positives: [""], concerns: [""], explanation: "")))
//}
