//
//  DocumentPickerCoordinator.swift
//  Kompresso
//
//  Handles document picker for importing videos from Files app
//

import SwiftUI
import UniformTypeIdentifiers

struct DocumentPicker: UIViewControllerRepresentable {
    @Environment(\.dismiss) var dismiss
    let onDocumentPicked: (URL) -> Void
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.video, .mpeg4Movie, .quickTimeMovie])
        picker.allowsMultipleSelection = false
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker
        
        init(_ parent: DocumentPicker) {
            self.parent = parent
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let selectedFileURL = urls.first else { return }
            
            // Start accessing a security-scoped resource
            if selectedFileURL.startAccessingSecurityScopedResource() {
                do {
                    // Copy to temp directory for processing
                    let tempDirectory = FileManager.default.temporaryDirectory
                    let tempURL = tempDirectory.appendingPathComponent(UUID().uuidString + ".mov")
                    
                    try FileManager.default.copyItem(at: selectedFileURL, to: tempURL)
                    parent.onDocumentPicked(tempURL)
                } catch {
                    print("Error copying file: \(error)")
                }
                
                selectedFileURL.stopAccessingSecurityScopedResource()
            }
            
            parent.dismiss()
        }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            parent.dismiss()
        }
    }
}
