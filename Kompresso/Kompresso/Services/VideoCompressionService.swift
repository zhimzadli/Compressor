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
    
    func compressVideo(
        url: URL,
        quality: CompressionQuality,
        progressHandler: @escaping (CompressionProgress) -> Void,
        completionHandler: @escaping (Result<URL, Error>) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            do {
                let asset = AVAsset(url: url)
                let tracks = try await asset.loadTracks(withMediaType: .video)
                
                guard let videoTrack = tracks.first else {
                    throw NSError(domain: "Kompresso", code: -1, userInfo: [NSLocalizedDescriptionKey: "No video track found"])
                }
                
                // Get original video properties
                let originalSize = try self.getFileSize(url: url)
                let naturalSize = try await videoTrack.load(.naturalSize)
                let transform = try await videoTrack.load(.transform)
                
                // Calculate target bitrate
                let duration = try await asset.load(.duration)
                let durationSeconds = CMTimeGetSeconds(duration)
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
                let audioTracks = try await asset.loadTracks(withMediaType: .audio)
                if let audioTrack = audioTracks.first {
                    try compositionAudioTrack?.insertTimeRange(
                        CMTimeRange(start: .zero, duration: duration),
                        of: audioTrack,
                        at: .zero
                    )
                }
                
                // Preserve metadata
                let metadata = try await asset.load(.metadata)
                composition.metadata = metadata
                
                // Configure export session
                guard let exportSession = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetPassthrough) else {
                    throw NSError(domain: "Kompresso", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to create export session"])
                }
                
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
                    AVNumberOfChannelsKey: 2,
                    AVSampleRateKey: 44100
                ]
                
                exportSession.videoSettings = videoSettings
                exportSession.audioSettings = audioSettings
                
                // Export with progress tracking
                let operation = BlockOperation()
                
                while exportSession.status == .exporting {
                    if operation.isCancelled { break }
                    
                    let progress = Double(exportSession.progress)
                    let currentSize = try? self.getFileSize(url: outputURL)
                    
                    DispatchQueue.main.async {
                        progressHandler(CompressionProgress(
                            progress: progress,
                            estimatedSize: Int64(Float(originalSize) * (1 - progress * (1 - quality.bitrateMultiplier))),
                            originalSize: originalSize,
                            compressedSize: currentSize
                        ))
                    }
                    
                    RunLoop.current.run(until: Date().addingTimeInterval(0.1))
                }
                
                exportSession.exportAsynchronously {
                    DispatchQueue.main.async {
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
