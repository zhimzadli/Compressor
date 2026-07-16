//
//  VideoCompressionService.swift
//  Kompresso
//
//  Handles video compression using AVFoundation with metadata preservation
//

import Foundation
import AVFoundation
import UIKit

class VideoCompressionService {
    
    enum CompressionQuality: String, CaseIterable, Identifiable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        
        var id: String { rawValue }
        
        var bitrateMultiplier: Float {
            switch self {
            case .low: return 0.3
            case .medium: return 0.5
            case .high: return 0.7
            }
        }
        
        var description: String {
            switch self {
            case .low: return "Smallest file size, lower quality"
            case .medium: return "Balanced size and quality"
            case .high: return "Larger file size, best quality"
            }
        }
    }
    
    struct CompressionProgress {
        let progress: Double
        let estimatedSize: Int64?
        let originalSize: Int64
        let compressedSize: Int64?
    }
    
    private var currentExportSession: AVAssetExportSession?
    private var progressObserver: NSKeyValueObservation?
    
    func compressVideo(
        url: URL,
        quality: CompressionQuality,
        progressHandler: @escaping (CompressionProgress) -> Void,
        completionHandler: @escaping (Result<URL, Error>) -> Void
    ) {
        Task(priority: .userInitiated) { [weak self] in
            guard let self = self else { return }
            
            do {
                let asset = AVAsset(url: url)
                
                // Load all required properties in parallel for better performance
                async let videoTracksTask = asset.loadTracks(withMediaType: .video)
                async let audioTracksTask = asset.loadTracks(withMediaType: .audio)
                async let durationTask = asset.load(.duration)
                async let metadataTask = asset.load(.metadata)
                
                let (videoTracks, audioTracks, duration, metadata) = try await (
                    videoTracksTask,
                    audioTracksTask,
                    durationTask,
                    metadataTask
                )
                
                guard let videoTrack = videoTracks.first else {
                    throw NSError(domain: "Kompresso", code: -1, userInfo: [NSLocalizedDescriptionKey: "No video track found"])
                }
                
                // Get original video properties
                let originalSize = try self.getFileSize(url: url)
                let naturalSize = try await videoTrack.load(.naturalSize)
                let transform = try await videoTrack.load(.transform)
                
                // Calculate target bitrate
                let durationSeconds = CMTimeGetSeconds(duration)
                guard durationSeconds > 0 else {
                    throw NSError(domain: "Kompresso", code: -6, userInfo: [NSLocalizedDescriptionKey: "Invalid video duration"])
                }
                let originalBitrate = Float(originalSize) * 8 / Float(durationSeconds)
                let targetBitrate = originalBitrate * quality.bitrateMultiplier
                
                // Create composition for metadata preservation
                let composition = AVMutableComposition()
                let compositionVideoTrack = composition.addMutableTrack(
                    withMediaType: .video,
                    preferredTrackID: kCMPersistentTrackID_Invalid
                )
                let compositionAudioTrack = composition.addMutableTrack(
                    withMediaType: .audio,
                    preferredTrackID: kCMPersistentTrackID_Invalid
                )
                
                // Add video track
                try compositionVideoTrack?.insertTimeRange(
                    CMTimeRange(start: .zero, duration: duration),
                    of: videoTrack,
                    at: .zero
                )
                compositionVideoTrack?.preferredTransform = transform
                
                // Add audio track if exists
                if let audioTrack = audioTracks.first {
                    try compositionAudioTrack?.insertTimeRange(
                        CMTimeRange(start: .zero, duration: duration),
                        of: audioTrack,
                        at: .zero
                    )
                }
                
                // Preserve metadata
                composition.metadata = metadata
                
                // Configure export session with appropriate preset
                guard let exportSession = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetMediumQuality) else {
                    throw NSError(domain: "Kompresso", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to create export session"])
                }
                
                self.currentExportSession = exportSession
                
                // Create output URL
                let outputDirectory = FileManager.default.temporaryDirectory
                let outputFilename = UUID().uuidString + ".mov"
                let outputURL = outputDirectory.appendingPathComponent(outputFilename)
                
                // Remove existing file if any
                try? FileManager.default.removeItem(at: outputURL)
                
                exportSession.outputURL = outputURL
                exportSession.outputFileType = .mov
                exportSession.shouldOptimizeForNetworkUse = true
                
                // Custom video settings for compression
                let videoSettings: [String: Any] = [
                    AVVideoCodecKey: AVVideoCodecType.h264,
                    AVVideoAverageBitRateKey: NSNumber(value: Int(targetBitrate)),
                    AVVideoExpectedSourceFrameRateKey: 30
                ]
                
                let audioSettings: [String: Any] = [
                    AVFormatIDKey: kAudioFormatMPEG4AAC,
                    AVEncoderBitRateKey: NSNumber(value: Int(targetBitrate * 0.2)),
                    AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
                    AVNumberOfChannelsKey: 2,
                    AVSampleRateKey: 44100
                ]
                
                exportSession.videoSettings = videoSettings
                exportSession.audioSettings = audioSettings
                
                // Observe progress using KVO for efficient updates
                self.progressObserver = exportSession.observe(\.progress, options: [.new]) { [weak self] session, change in
                    guard let self = self,
                          let newProgress = change.newValue as? Double else { return }
                    
                    let currentSize = try? self.getFileSize(url: outputURL)
                    
                    progressHandler(CompressionProgress(
                        progress: newProgress,
                        estimatedSize: Int64(Float(originalSize) * (1 - newProgress * (1 - quality.bitrateMultiplier))),
                        originalSize: originalSize,
                        compressedSize: currentSize
                    ))
                }
                
                exportSession.exportAsynchronously { [weak self] in
                    DispatchQueue.main.async {
                        self?.progressObserver?.invalidate()
                        self?.currentExportSession = nil
                        
                        switch exportSession.status {
                        case .completed:
                            completionHandler(.success(outputURL))
                        case .failed:
                            completionHandler(.failure(exportSession.error ?? NSError(domain: "Kompresso", code: -3, userInfo: nil)))
                        case .cancelled:
                            completionHandler(.failure(NSError(domain: "Kompresso", code: -4, userInfo: [NSLocalizedDescriptionKey: "Export cancelled"])))
                        default:
                            completionHandler(.failure(NSError(domain: "Kompresso", code: -5, userInfo: [NSLocalizedDescriptionKey: "Unknown error"])))
                        }
                    }
                }
                
            } catch {
                DispatchQueue.main.async {
                    completionHandler(.failure(error))
                }
            }
        }
    }
    
    func cancelCompression() {
        progressObserver?.invalidate()
        currentExportSession?.cancelExport()
        currentExportSession = nil
    }
    
    private func getFileSize(url: URL) throws -> Int64 {
        let resources = try url.resourceValues(forKeys: [.fileSizeKey])
        return Int64(resources.fileSize ?? 0)
    }
    
    func formatFileSize(_ size: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: size)
    }
}
