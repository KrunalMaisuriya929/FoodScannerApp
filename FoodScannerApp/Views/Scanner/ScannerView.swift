//
//  ScannerView.swift
//  FoodScannerApp
//
//  Created by Krunal on 13/12/25.
//

import SwiftUI

struct ScannerView: View {
    
    @StateObject private var scannerVM = ScannerViewModel()
    @StateObject private var analysisVM = AnalysisViewModel()
    
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var showAnalysisView = false
    @State private var sourceType: UIImagePickerController.SourceType = .photoLibrary
    
    
    var body: some View {
        NavigationView {
            ZStack{
                ScrollView{
                    VStack(spacing: 24){
                        if scannerVM.isProcessing{
                            processingView
                        } else if let scanResult = scannerVM.scanResult{
                            scanResultView(scanResult)
                        } else {
                            emptyStateView
                        }
                    }
                    .padding()
                }
                
                if scannerVM.errorMessage != nil{
                    VStack{
                        Spacer()
                        errorBanner
                    }
                    .transition(.move(edge: .bottom))
                    .animation(.spring(), value: scannerVM.errorMessage)
                }
            }
            .navigationTitle("Food Scanner")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $selectedImage, sourceType: sourceType)
            }
            .sheet(isPresented: $showAnalysisView) {
                if let scanResult = scannerVM.scanResult {
                    AnalysisView(scanResult: scanResult, viewModel: analysisVM)
                }
            }
            .onChange(of: selectedImage) { _, newImage in
                if let image = newImage {
                    Task{
                        await scannerVM.processImage(image)
                    }
                    selectedImage = nil
                }
            }
        }
    }
    
    private var processingView: some View{
        VStack(spacing: 20){
            ProgressView()
                .scaleEffect(1.5)
                .padding()
            
            Text("Scanning Image...")
                .font(.headline)
            
            Text("Extracting text using Apple Vision")
                .font(.caption)
                .foregroundStyle(.secondary)
            
        }
        .frame(maxWidth: .infinity, minHeight: 300)
    }
    
    private func scanResultView(_ result: ScanResult) -> some View {

        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 12) {
                HStack{
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    
                    Text("Text Extracted Successfully")
                        .font(.headline)
                }
                
                ScrollView{
                    Text("")
                        .font(.system(.caption, design: .monospaced))
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                }
                .frame(height: 150)
            }
            
            Button {
                
            } label: {
                HStack {
                    Image(systemName: "sparkles")
                    Text("Analyze Food")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
                .shadow(radius: 2)
            }
            
            Button {
                
            } label: {
                Text("Scan Another")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 32){
            Spacer()
            
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 80))
                .foregroundStyle(.blue)
            
            VStack(spacing: 12){
                Text("Scan a Food Label")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Take a photo or choose from your library to analyze ingredients and get a health score")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            VStack{
                Button(action: {
                    sourceType = .camera
                    showImagePicker = true
                }, label: {
                    HStack {
                        Image(systemName: "camera.fill")
                        Text("Take Photo")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                })
                
                Button {
                    sourceType = .photoLibrary
                    showImagePicker = true
                } label: {
                    HStack {
                        Image(systemName: "photo.fill")
                        Text("Choose from Library")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
        }
    }
    
    private var errorBanner: some View{
        HStack{
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            
            Text(scannerVM.errorMessage ?? "")
                .font(.subheadline)
            
            Spacer()
            
            Button {
                scannerVM.errorMessage = nil
            } label: {
                Image(systemName: "xmark")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
        .padding()
    }
    
}

#Preview {
    ScannerView()
}
