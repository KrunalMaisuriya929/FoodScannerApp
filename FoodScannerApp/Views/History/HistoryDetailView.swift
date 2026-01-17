//
//  HistoryDetailView.swift
//  FoodScannerApp
//
//  Created by Krunal on 18/12/25.
//

import SwiftUI

struct HistoryDetailView: View {
    
    let item : FoodItem
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let imageData = item.imageData,
                       let image = UIImage(data: imageData){
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .clipShape(.rect(cornerRadius: 12))
                    }
                    
                    VStack(alignment: .leading, spacing: 8){
                        Text(item.name)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        HStack{
                            Image(systemName: "calendar")
                            Text(item.timestamp, style: .date)
                            Text("at")
                            Text(item.timestamp, style: .time)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                    
                    healthScoreSummary(item.healthScore)
                    
                    if item.nutritionData.isComplete {
                        nutritionSummary(item.nutritionData)
                    }
                    
                    if !item.ingredients.isEmpty{
                        ingredientsList(item.ingredients)
                    }
                }
                .padding(.bottom, 24)
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func healthScoreSummary(_ score: HealthScore) -> some View {
        VStack(spacing: 12){
            HStack{
                Text(score.category.emoji)
                    .font(.largeTitle)
                
                Text("\(score.overallScore)/100")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(Color(score.category.ColorName))
                Text("•")
                    .foregroundColor(.secondary)
                Text(score.category.rawValue)
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            Text(score.explanation)
                .font(.subheadline)
                .multilineTextAlignment(.center)
        }
        .padding()
        .backgroundStyle(Color.gray.opacity(0.05))
        .clipShape(.rect(cornerRadius: 16))
        .padding(.horizontal)
    }
    
    private func nutritionSummary(_ nutrition: NutritionData) -> some View {
        VStack(alignment: .leading, spacing: 12){
            Text("Nutrition")
                .font(.headline)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12){
                if let calories = nutrition.calories{
                    nutritionBox(value: "\(Int(calories))", label: "Calories")
                }
                if let protein = nutrition.protein{
                    nutritionBox(value: "\(Int(protein))", label: "Protein")
                }
                if let carbs = nutrition.carbohydrates {
                    nutritionBox(value: "\(Int(carbs))g", label: "Carbs")
                }
                if let fat = nutrition.fat {
                    nutritionBox(value: "\(Int(fat))g", label: "Fat")
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(16)
        .padding(.horizontal)
    }
    
    
    private func nutritionBox(value: String, label: String)-> some View {
        VStack(spacing: 4){
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
    
    private func ingredientsList(_ ingrediants: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12){
            Text("Ingredients \(ingrediants.count)")
                .font(.headline)
            
            ForEach(Array(ingrediants.prefix(10).enumerated()), id: \.offset) { index, ingrediant in
                HStack(alignment: .top){
                    Text("\(index + 1)")
                        .foregroundStyle(.secondary)
                        .frame(width: 24, alignment: .leading)
                    
                    Text(ingrediant)
                        .font(.subheadline)
                }
            }
            
            if ingrediants.count > 10 {
                Text("+ \(ingrediants.count - 10) more")
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .clipShape(.rect(cornerRadius: 16))
        .padding(.horizontal)
    }
}


#Preview {
    HistoryDetailView(item: FoodItem(
        id: UUID(),
        name: "Protein Bar",
        scannedText: "Chocolate peanut butter protein bar",
        nutritionData: NutritionData(
            servingSize: "", calories: 0.0, protein: 0.0, carbohydrates: 0.0, fat: 0.0, fiber: 0.0, sugar: 0.0, sodium: 0.0
        ),
        ingredients: [
            "Whey Protein",
            "Peanuts",
            "Cocoa",
            "Natural Flavors"
        ],
        healthScore: HealthScore(overallScore: 0, category: HealthScore.ScoreCategory.excellent, positives: [""], concerns: [""], explanation: "")
    ))
}

