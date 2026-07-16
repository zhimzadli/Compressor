//
//  VideoLibraryService.swift
//  Kompresso
//
//  Handles saving compressed videos to photo library and deleting originals
//

import Foundation
import Photos
import UIKit

class VideoLibraryService {
    
    enum LibraryError: LocalizedError {
        case authorizationDenied
        case saveFailed
        case deleteFailed
        
        var errorDescription: String? {
            switch self {
            case .authorizationDenied:
                return "Photo library access denied"
            case .saveFailed:
                return "Failed to save video to library"
            case .deleteFailed:
                return "Failed to delete original video"
            }
        }
    }
    
    func requestAuthorization() async -> PHAuthorizationStatus {
        return await PHPhotoLibrary.requestAuthorization(for: .readWrite)
    }
    
    func saveVideoToLibrary(
        url: URL,
        shouldDeleteOriginal: Bool,
        originalURL: URL?,
        completionHandler: @escaping (Result<Bool, Error>) -> Void
    ) {
        Task {
            let status = await requestAuthorization()
            
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async {
                    completionHandler(.failure(LibraryError.authorizationDenied))
                }
                return
            }
            
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
            }) { success, error in
                if success && shouldDeleteOriginal, let originalURL = originalURL {
                    // Delete original from file system (not from photos - user must do that manually)
                    try? FileManager.default.removeItem(at: originalURL)
                }
                
                DispatchQueue.main.async {
                    if success {
                        completionHandler(.success(true))
                    } else {
                        completionHandler(.failure(error ?? LibraryError.saveFailed))
                    }
                }
            }
        }
    }
    
    func getVideoFromPhotos(assetId: String) async throws -> AVAsset? {
        let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [assetId], options: nil)
        
        guard let asset = fetchResult.firstObject else {
            return nil
        }
        
        return await withCheckedContinuation { continuation in
            let options = PHVideoRequestOptions()
            options.isNetworkAccessAllowed = true
            options.deliveryMode = .highQualityFormat
            
            PHImageManager.default().requestAVAsset(
                forVideo: asset,
                options: options
            ) { avAsset, _, _ in
                continuation.resume(returning: avAsset)
            }
        }
    }
}
