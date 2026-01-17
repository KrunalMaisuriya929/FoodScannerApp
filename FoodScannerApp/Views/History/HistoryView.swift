//
//  HistoryView.swift
//  FoodScannerApp
//
//  Created by Krunal on 15/12/25.
//

import SwiftUI

struct HistoryView: View {
    
    @StateObject private var viewModel = HistoryViewModel()
    
    var body: some View {
        NavigationStack{
            Group{
                if viewModel.isLoading {
                    ProgressView("Loading History")
                } else if viewModel.foodItems.isEmpty {
                    emptyHistoryView
                } else {
                    Historylistview
                }
            }
        }
        
    }

    private var emptyHistoryView : some View {
        VStack(spacing : 24){
            Image(systemName: "try.fill")
                .font(.system(size: 64))
                .foregroundStyle(.gray)
            
            Text("No Scanned Items Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Your scanned food items will appear here")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    private var Historylistview : some View {
        List{
            ForEach(viewModel.foodItems){ item in
                HistoryRowView(item: item)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.selectItem(item)
                    }
            }
            .onDelete(perform: { indexSet in
                for index in indexSet{
                    let item = viewModel.foodItems[index]
                    task {
                        await viewModel.deleteItem(item.id)
                    }
                }
            })
        }
        .listStyle(.plain)
    }
    
}

#Preview {
    HistoryView()
}
