//
//  AnalysisView.swift
//  FoodScannerApp
//
//  Created by Krunal on 24/12/25.
//

import SwiftUI

struct AnalysisView: View {
    
    let scanResult : ScanResult
    @ObservedObject var viewModel : AnalysisViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack{
            ZStack{
                ScrollView{
                    if viewModel.isAnalyzing{
                        analyzingView
                    } else if let item = viewModel.currentItem {
                        foodItemDetailView(item)
                    }
                }
                
                if viewModel.showSaveConfirmation {
                    VStack{
                        Spacer()
                        
                        saveConfirmationBanner
                    }
                    .transition(.move(edge: .bottom))
                }
            }
            .navigationTitle("Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar{
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done"){
                        viewModel.reset()
                        dismiss()
                    }
                }
            }
            .task {
                if viewModel.currentItem == nil && !viewModel.isAnalyzing {
                    await viewModel.analyze(scanResult: scanResult)
                }
            }
        }
        
    }
    
    private var analyzingView: some View {
        VStack(spacing: 24){
            Spacer()
            
            ProgressView()
                .scaleEffect(1.5)
                .padding()
            
            Text("Analysing with AI...")
                .font(.headline)
            
            Text("Parsing ingredients and calculating health score")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func foodItemDetailView(_ item: FoodItem) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(item.name)
                .font(.title)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            healthScoreCard(item.healthScore)
            
            if item.nutritionData.isComplete {
                nutritionFactsCard(item.nutritionData)
            }
            
            if !item.ingredients.isEmpty {
                ingredientsCard(item.ingredients)
            }
            
            Button(action: {
                Task {
                    await viewModel.saveCurrentItem()
                }
            }) {
                HStack {
                    Image(systemName: "square.and.arrow.down.fill")
                    Text("Save to History")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
    }
    
    private func healthScoreCard(_ score: HealthScore) -> some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                    .frame(width: 160, height: 160)
                
                Circle()
                    .trim(from: 0, to: CGFloat(score.overallScore) / 100)
                    .stroke(
                        Color(score.category.ColorName),
                        style: StrokeStyle(lineWidth: 20, lineCap: .round)
                    )
                    .frame(width: 160, height: 160)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: score.overallScore)
                
                VStack(spacing: 4) {
                    Text("\(score.overallScore)")
                        .font(.system(size: 52, weight: .bold))
                    Text(score.category.rawValue)
                        .font(.headline)
                        .foregroundColor(Color(score.category.ColorName))
                }
            }
            .padding()
            
            Text(score.explanation)
                .font(.body)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if !score.positives.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Positives", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                        .foregroundColor(.green)
                    
                    ForEach(score.positives, id: \.self) { positive in
                        HStack(alignment: .top) {
                            Text("•")
                            Text(positive)
                                .font(.subheadline)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal)
            }
            
            if !score.concerns.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Concerns", systemImage: "exclamationmark.triangle.fill")
                        .font(.headline)
                        .foregroundColor(.orange)
                    
                    ForEach(score.concerns, id: \.self) { concern in
                        HStack(alignment: .top) {
                            Text("•")
                            Text(concern)
                                .font(.subheadline)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal)
            }
        }
    }
    
    
    private func nutritionFactsCard(_ nutrition: NutritionData) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Nutrition Facts", systemImage: "chart.bar.fill")
                .font(.headline)
            
            Divider()
            
            if let calories = nutrition.calories {
                nutritionRow(label: "Calories", value: "\(Int(calories))", icon: "flame.fill")
            }
            if let protein = nutrition.protein {
                nutritionRow(label: "Protein", value: "\(Int(protein))g", icon: "figure.strengthtraining.traditional")
            }
            if let carbs = nutrition.carbohydrates {
                nutritionRow(label: "Carbohydrates", value: "\(Int(carbs))g", icon: "leaf.fill")
            }
            if let fat = nutrition.fat {
                nutritionRow(label: "Fat", value: "\(Int(fat))g", icon: "drop.fill")
            }
            if let fiber = nutrition.fiber {
                nutritionRow(label: "Fiber", value: "\(Int(fiber))g", icon: "figure.walk")
            }
            if let sugar = nutrition.sugar {
                nutritionRow(label: "Sugar", value: "\(Int(sugar))g", icon: "cube.fill")
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(16)
        .padding(.horizontal)
    }
    
    private func nutritionRow(label: String, value: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
    
    private func ingredientsCard(_ ingredients: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Ingredients", systemImage: "list.bullet")
                .font(.headline)
            
            Divider()
            
            ForEach(Array(ingredients.enumerated()), id: \.offset) { index, ingredient in
                HStack(alignment: .top) {
                    Text("\(index + 1).")
                        .foregroundColor(.secondary)
                        .frame(width: 24, alignment: .leading)
                    Text(ingredient)
                        .font(.subheadline)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(16)
        .padding(.horizontal)
    }
    
    private var saveConfirmationBanner: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
            Text("Saved to History!")
                .fontWeight(.semibold)
        }
        .foregroundColor(.white)
        .padding()
        .background(Color.green)
        .cornerRadius(12)
        .padding()
        .shadow(radius: 4)
    }
    
}

#Preview {
    AnalysisView(scanResult: ScanResult(image: Data(), extractedText: "", confidence: 0.87), viewModel: AnalysisViewModel())
}
