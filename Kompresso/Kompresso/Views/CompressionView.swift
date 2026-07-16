//
//  CompressionView.swift
//  Kompresso
//
//  View for compression controls, progress, and preview
//

import SwiftUI
import AVKit

struct CompressionView: View {
    @ObservedObject var viewModel: CompressionViewModel
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Video Info Card
                VideoInfoCard(viewModel: viewModel)
                
                // Quality Selection
                if !viewModel.isCompressing && viewModel.compressedVideoURL == nil {
                    QualityPicker(viewModel: viewModel)
                }
                
                // Progress View
                if viewModel.isCompressing {
                    ProgressView(value: viewModel.compressionProgress)
                        .progressViewStyle(LinearProgressViewStyle(tint: accentColor))
                        .padding()
                    
                    Text("\(Int(viewModel.compressionProgress * 100))% Complete")
                        .font(.headline)
                        .foregroundColor(textColor)
                    
                    if let estimated = viewModel.estimatedSize {
                        Text("Estimated: \(viewModel.formatSize(estimated))")
                            .font(.caption)
                            .foregroundColor(textColor.opacity(0.7))
                    }
                }
                
                // Preview Player
                if let player = viewModel.previewPlayer {
                    VideoPreviewPlayer(player: player)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                }
                
                // Action Buttons
                VStack(spacing: 12) {
                    if viewModel.compressedVideoURL != nil {
                        Button(action: {
                            settingsManager.triggerHaptic(.medium)
                            viewModel.saveToLibrary()
                        }) {
                            Label("Save to Library", systemImage: "square.and.arrow.down")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(accentColor)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        
                        Toggle("Delete original after saving", isOn: $viewModel.shouldDeleteOriginal)
                            .font(.caption)
                            .foregroundColor(textColor.opacity(0.7))
                            .padding(.horizontal)
                        
                        Button(action: {
                            settingsManager.triggerHaptic(.light)
                            viewModel.reset()
                        }) {
                            Label("Compress Another Video", systemImage: "arrow.clockwise")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.gray.opacity(0.3))
                                .foregroundColor(textColor)
                                .cornerRadius(12)
                        }
                    } else if !viewModel.isCompressing {
                        Button(action: {
                            settingsManager.triggerHaptic(.medium)
                            viewModel.startCompression()
                        }) {
                            Label("Start Compression", systemImage: "play.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(accentColor)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    private var accentColor: Color {
        settingsManager.isLightTheme ? Color.blue : Color.systemBlue
    }
    
    private var textColor: Color {
        settingsManager.isLightTheme ? Color.primary : Color.white
    }
}

struct VideoInfoCard: View {
    @ObservedObject var viewModel: CompressionViewModel
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "video.badge.plus")
                    .font(.title2)
                    .foregroundColor(accentColor)
                Text("Selected Video")
                    .font(.headline)
                    .foregroundColor(textColor)
            }
            
            Divider()
            
            HStack {
                Text("Original Size:")
                    .foregroundColor(textColor.opacity(0.7))
                Spacer()
                Text(viewModel.formatSize(viewModel.originalSize))
                    .fontWeight(.semibold)
                    .foregroundColor(textColor)
            }
            
            if let compressed = viewModel.compressedSize {
                HStack {
                    Text("Compressed Size:")
                        .foregroundColor(textColor.opacity(0.7))
                    Spacer()
                    Text(viewModel.formatSize(compressed))
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                
                let savings = Double(viewModel.originalSize - compressed) / Double(viewModel.originalSize) * 100
                if savings > 0 {
                    HStack {
                        Image(systemName: "arrow.down.right")
                            .foregroundColor(.green)
                        Text(String(format: "%.1f%% smaller", savings))
                            .foregroundColor(.green)
                    }
                    .font(.caption)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var accentColor: Color {
        settingsManager.isLightTheme ? Color.blue : Color.systemBlue
    }
    
    private var textColor: Color {
        settingsManager.isLightTheme ? Color.primary : Color.white
    }
}

struct QualityPicker: View {
    @ObservedObject var viewModel: CompressionViewModel
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Compression Quality")
                .font(.headline)
                .foregroundColor(textColor)
            
            Picker("Quality", selection: $viewModel.selectedQuality) {
                ForEach(VideoCompressionService.CompressionQuality.allCases) { quality in
                    Text(quality.rawValue).tag(quality)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .tint(accentColor)
            
            Text(viewModel.selectedQuality.description)
                .font(.caption)
                .foregroundColor(textColor.opacity(0.7))
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var accentColor: Color {
        settingsManager.isLightTheme ? Color.blue : Color.systemBlue
    }
    
    private var textColor: Color {
        settingsManager.isLightTheme ? Color.primary : Color.white
    }
}

struct VideoPreviewPlayer: View {
    let player: AVPlayer
    
    var body: some View {
        VideoPlayer(player: player)
            .aspectRatio(16/9, contentMode: .fit)
            .disabled(true)
    }
}

#Preview {
    NavigationView {
        CompressionView(viewModel: CompressionViewModel())
            .environmentObject(SettingsManager.shared)
    }
}
