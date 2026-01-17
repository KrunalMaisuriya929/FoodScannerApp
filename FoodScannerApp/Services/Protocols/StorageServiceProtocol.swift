//
//  StorageServiceProtocol.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import Foundation

protocol StorageServiceProtocol {
    func save(_ item: FoodItem) async throws
    func fetchAll() async throws -> [FoodItem]
    func fetch(by id: UUID) async throws -> FoodItem?
    func delete(_ id: UUID) async throws
    func deleteAll() async throws
    
}
