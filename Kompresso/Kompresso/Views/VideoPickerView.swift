//
//  VideoPickerView.swift
//  Kompresso
//
//  View for selecting videos from photo library or files
//

import SwiftUI
import PhotosUI

struct VideoPickerView: View {
    @ObservedObject var viewModel: CompressionViewModel
    @State private var selectedItem: PhotosPickerItem?
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        VStack(spacing: 30) {
            // App Icon/Logo
            Image(systemName: "video.fill")
                .font(.system(size: 80))
                .foregroundColor(accentColor)
            
            Text("Select a Video to Compress")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(textColor)
            
            Text("Choose from your photo library or files")
                .font(.subheadline)
                .foregroundColor(textColor.opacity(0.7))
                .multilineTextAlignment(.center)
            
            // Photo Library Picker
            PhotosPicker(selection: $selectedItem, matching: .videos) {
                Label("Choose from Library", systemImage: "photo.on.rectangle")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .onChange(of: selectedItem) { newItem in
                Task {
                    if let item = newItem,
                       let data = try? await item.loadTransferable(type: Data.self),
                       let tempURL = saveTempFile(data) {
                        settingsManager.triggerHaptic(.medium)
                        viewModel.selectVideo(url: tempURL)
                    }
                }
            }
            
            // File Import Button
            Button(action: {
                settingsManager.triggerHaptic(.light)
                // Document picker would be triggered here
            }) {
                Label("Import from Files", systemImage: "folder")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.3))
                    .foregroundColor(textColor)
                    .cornerRadius(12)
            }
            
            Spacer()
            
            // Features list
            VStack(alignment: .leading, spacing: 10) {
                FeatureRow(icon: "sparkles", text: "Native iOS compression")
                FeatureRow(icon: "lock.shield", text: "No ads, 100% local processing")
                FeatureRow(icon: "doc.text", text: "Preserves metadata")
                FeatureRow(icon: "arrow.down.doc", text: "Reduce file size up to 70%")
            }
            .font(.caption)
            .foregroundColor(textColor.opacity(0.6))
        }
        .padding()
    }
    
    private func saveTempFile(_ data: Data) -> URL? {
        let tempDir = FileManager.default.temporaryDirectory
        let tempURL = tempDir.appendingPathComponent(UUID().uuidString + ".mov")
        try? data.write(to: tempURL)
        return tempURL
    }
    
    private var accentColor: Color {
        settingsManager.isLightTheme ? Color.blue : Color.systemBlue
    }
    
    private var textColor: Color {
        settingsManager.isLightTheme ? Color.primary : Color.white
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 20)
            Text(text)
        }
    }
}

#Preview {
    VideoPickerView(viewModel: CompressionViewModel())
        .environmentObject(SettingsManager.shared)
}
