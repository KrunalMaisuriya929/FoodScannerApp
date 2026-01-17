//
//  LocalStorageService.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation

class LocalStorageService: StorageServiceProtocol {
    
    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    private var storageURL: URL {
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let foodItemsPath = documentsPath.appendingPathComponent("FoodItems", isDirectory: true)
        
        if !fileManager.fileExists(atPath: foodItemsPath.path) {
            try? fileManager.createDirectory(at: foodItemsPath, withIntermediateDirectories: true)
        }
        
        return foodItemsPath
    }
    
    func save(_ item: FoodItem) async throws {
        let fileURL = storageURL.appendingPathComponent("\(item.id.uuidString).json")
        let data = try encoder.encode(item)
        try data.write(to: fileURL)
    }
    
    func fetchAll() async throws -> [FoodItem] {
        let fileURLs = try fileManager.contentsOfDirectory(
            at: storageURL,
            includingPropertiesForKeys: nil
        )
        
        let items = try fileURLs
            .filter { $0.pathExtension == "json" }
            .compactMap { url -> FoodItem? in
                guard let data = try? Data(contentsOf: url) else { return nil }
                return try? decoder.decode(FoodItem.self, from: data)
            }
            .sorted { $0.timestamp > $1.timestamp }
        
        return items
    }
    
    func fetch(by id: UUID) async throws -> FoodItem? {
        let fileURL = storageURL.appendingPathComponent("\(id.uuidString).json")
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        
        let data = try Data(contentsOf: fileURL)
        return try decoder.decode(FoodItem.self, from: data)
    }
    
    func delete(_ id: UUID) async throws {
        let fileURL = storageURL.appendingPathComponent("\(id.uuidString).json")
        if fileManager.fileExists(atPath: fileURL.path) {
            try fileManager.removeItem(at: fileURL)
        }
    }
    
    func deleteAll() async throws {
        let fileURLs = try fileManager.contentsOfDirectory(at: storageURL, includingPropertiesForKeys: nil)
        for url in fileURLs where url.pathExtension == "json" {
            try fileManager.removeItem(at: url)
        }
    } 
}
