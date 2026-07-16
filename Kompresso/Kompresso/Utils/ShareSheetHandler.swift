//
//  ShareSheetHandler.swift
//  Kompresso
//
//  Handles share sheet integration for opening media files from anywhere in iOS
//

import SwiftUI
import UniformTypeIdentifiers

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - URL Extension for Quick Look Preview

extension URL {
    func previewQuickLook() -> some View {
        QuickLookPreview(url: self)
    }
}

struct QuickLookPreview: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> QLPreviewController {
        let controller = QLPreviewController()
        controller.dataSource = context.coordinator
        return controller
    }
    
    func updateUIViewController(_ uiViewController: QLPreviewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(url: url)
    }
    
    class Coordinator: NSObject, QLPreviewControllerDataSource {
        let url: URL
        
        init(url: URL) {
            self.url = url
        }
        
        func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
            return 1
        }
        
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            return url as QLPreviewItem
        }
    }
}

// MARK: - File Provider Support for Share Sheet

class ShareSheetHandler: ObservableObject {
    @Published var importedVideoURL: URL?
    @Published var showImporter = false
    
    func handleSharedVideo(from context: NSUserActivity) async -> URL? {
        guard let userActivity = context as? NSUserActivity,
              let incomingURL = userActivity.webpageURL ?? context.referrerURL else {
            return nil
        }
        
        // Handle file URLs from share sheet
        if incomingURL.isFileURL {
            return await copySharedFileToTemp(incomingURL)
        }
        
        return nil
    }
    
    private func copySharedFileToTemp(_ url: URL) async -> URL? {
        guard url.startAccessingSecurityScopedResource() else {
            return nil
        }
        
        defer {
            url.stopAccessingSecurityScopedResource()
        }
        
        do {
            let tempDir = FileManager.default.temporaryDirectory
            let tempURL = tempDir.appendingPathComponent(UUID().uuidString + ".mov")
            try FileManager.default.copyItem(at: url, to: tempURL)
            return tempURL
        } catch {
            print("Error copying shared file: \(error)")
            return nil
        }
    }
}

// MARK: - UTType Extension

extension UTType {
    static var supportedVideoTypes: [UTType] {
        [.mpeg4Movie, .quickTimeMovie, .video, .movie]
    }
}
