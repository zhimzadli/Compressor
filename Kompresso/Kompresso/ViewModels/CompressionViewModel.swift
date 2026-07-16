//
//  CompressionViewModel.swift
//  Kompresso
//
//  ViewModel for managing video compression state and operations
//

import Foundation
import SwiftUI
import AVKit
import Photos

@MainActor
class CompressionViewModel: ObservableObject {
    @Published var selectedVideoURL: URL?
    @Published var compressedVideoURL: URL?
    @Published var isCompressing = false
    @Published var compressionProgress: Double = 0
    @Published var originalSize: Int64 = 0
    @Published var compressedSize: Int64?
    @Published var estimatedSize: Int64?
    @Published var selectedQuality: VideoCompressionService.CompressionQuality = .medium
    @Published var shouldDeleteOriginal = false
    @Published var showSettings = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var showSuccess = false
    @Published var previewPlayer: AVPlayer?
    
    private let compressionService = VideoCompressionService()
    private let libraryService = VideoLibraryService()
    
    func selectVideo(url: URL) {
        selectedVideoURL = url
        compressedVideoURL = nil
        compressionProgress = 0
        compressedSize = nil
        estimatedSize = nil
        errorMessage = nil
        loadVideoInfo(url: url)
    }
    
    private func loadVideoInfo(url: URL) {
        Task {
            do {
                let resources = try url.resourceValues(forKeys: [.fileSizeKey])
                originalSize = Int64(resources.fileSize ?? 0)
            } catch {
                print("Failed to load video info: \(error)")
            }
        }
    }
    
    func startCompression() {
        guard let videoURL = selectedVideoURL else { return }
        
        isCompressing = true
        compressionProgress = 0
        
        compressionService.compressVideo(
            url: videoURL,
            quality: selectedQuality,
            progressHandler: { [weak self] progress in
                Task { @MainActor in
                    self?.compressionProgress = progress.progress
                    self?.originalSize = progress.originalSize
                    self?.compressedSize = progress.compressedSize
                    self?.estimatedSize = progress.estimatedSize
                }
            },
            completionHandler: { [weak self] result in
                Task { @MainActor in
                    self?.isCompressing = false
                    
                    switch result {
                    case .success(let url):
                        self?.compressedVideoURL = url
                        self?.loadPreviewPlayer(url: url)
                        self?.showSuccess = true
                    case .failure(let error):
                        self?.errorMessage = error.localizedDescription
                        self?.showError = true
                    }
                }
            }
        )
    }
    
    private func loadPreviewPlayer(url: URL) {
        previewPlayer = AVPlayer(url: url)
    }
    
    func saveToLibrary() {
        guard let compressedURL = compressedVideoURL else { return }
        
        libraryService.saveVideoToLibrary(
            url: compressedURL,
            shouldDeleteOriginal: shouldDeleteOriginal,
            originalURL: selectedVideoURL
        ) { [weak self] result in
            Task { @MainActor in
                switch result {
                case .success:
                    self?.showSuccess = true
                    self?.errorMessage = "Video saved to library!"
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    self?.showError = true
                }
            }
        }
    }
    
    func reset() {
        selectedVideoURL = nil
        compressedVideoURL = nil
        compressionProgress = 0
        originalSize = 0
        compressedSize = nil
        estimatedSize = nil
        previewPlayer = nil
        errorMessage = nil
        showSuccess = false
    }
    
    func formatSize(_ size: Int64?) -> String {
        guard let size = size else { return "Unknown" }
        return compressionService.formatFileSize(size)
    }
}
