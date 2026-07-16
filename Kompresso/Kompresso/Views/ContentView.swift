//
//  ContentView.swift
//  Kompresso
//
//  Main view for video compression with light theme support
//

import SwiftUI
import AVKit

struct ContentView: View {
    @StateObject private var viewModel = CompressionViewModel()
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        NavigationView {
            ZStack {
                backgroundColor
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    if viewModel.selectedVideoURL == nil {
                        VideoPickerView(viewModel: viewModel)
                    } else {
                        CompressionView(viewModel: viewModel)
                    }
                }
                .padding()
            }
            .navigationTitle("Kompresso")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { 
                        settingsManager.triggerHaptic(.light)
                        viewModel.showSettings.toggle()
                    }) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(textColor)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showSettings) {
                SettingsView()
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "An unknown error occurred")
            }
            .alert("Success", isPresented: $viewModel.showSuccess) {
                Button("OK", role: .cancel) { }
                if viewModel.compressedVideoURL != nil {
                    Button("Save to Library") {
                        viewModel.saveToLibrary()
                    }
                }
            } message: {
                Text(viewModel.errorMessage ?? "Operation completed successfully!")
            }
        }
        .preferredColorScheme(settingsManager.isLightTheme ? .light : .dark)
    }
    
    private var backgroundColor: Color {
        settingsManager.isLightTheme ? Color(UIColor.systemBackground) : Color.black
    }
    
    private var textColor: Color {
        settingsManager.isLightTheme ? Color.primary : Color.white
    }
}

#Preview {
    ContentView()
        .environmentObject(SettingsManager.shared)
}
