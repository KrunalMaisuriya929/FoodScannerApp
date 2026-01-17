//
//  HistoryViewModel.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation
import SwiftUI

@MainActor
class HistoryViewModel : ObservableObject {
    
    @Published var foodItems: [FoodItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedItem: FoodItem?
    
    private let storageService: StorageServiceProtocol
    
    
    init(storageService: StorageServiceProtocol = LocalStorageService()) {
        self.storageService = storageService
    }
    
    func loadHistory() async{
        isLoading = true
        errorMessage = nil
        
        do{
            foodItems = try await storageService.fetchAll()
        }catch{
            errorMessage = "Failed to load history: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    func deleteItem(_ id: UUID) async {
        do{
            try await storageService.delete(id)
            foodItems.removeAll { $0.id == id }
        }catch{
            errorMessage = "Failed to delete: \(error.localizedDescription)"
        }
    }
    
    func clearHistory() async {
        do{
            try await storageService.deleteAll()
            foodItems.removeAll()
        }catch{
            errorMessage = "Failed to celar History: \(error.localizedDescription)"
        }
    }
    
    func selectItem(_ item: FoodItem) {
        selectedItem = item
    }
    
    func deleteItem()  {
        selectedItem = nil
    }
}
