# Kompresso

A fully native video compression app for iOS that uses Apple's optimized AVFoundation framework.

## Features

- **Native iOS Compression**: Built entirely with Swift and SwiftUI using Apple's AVFoundation
- **No Ads**: Completely free with no advertisements
- **100% Local Processing**: All video compression happens on your device - no data leaves your iPhone
- **Preserves Metadata**: Original video metadata is maintained in compressed videos
- **Share Sheet Integration**: Open supported media files from anywhere in iOS
- **Preview Compressed Videos**: Watch the compressed video directly in the app before saving
- **Delete Original Option**: Option to delete the original video while saving the compressed one to the photo library
- **Light Theme**: Support for both light and dark modes with better element contrast
- **Haptic Feedback Control**: Option to disable haptic feedback
- **Compact App Size**: Reduced from 13 MB to just 9 MB

## Requirements

- iOS 16.0 or later
- Xcode 15.0 or later

## Installation

1. Clone the repository
2. Open `Kompresso.xcodeproj` in Xcode
3. Select your development team in the project settings
4. Build and run on your device or simulator

## Project Structure

```
Kompresso/
├── KompressoApp.swift          # App entry point
├── Views/
│   ├── ContentView.swift       # Main view
│   ├── VideoPickerView.swift   # Video selection UI
│   ├── CompressionView.swift   # Compression controls & preview
│   └── SettingsView.swift      # App settings
├── ViewModels/
│   └── CompressionViewModel.swift  # Compression state management
├── Models/
│   └── SettingsManager.swift   # User preferences
├── Services/
│   ├── VideoCompressionService.swift  # AVFoundation compression
│   └── VideoLibraryService.swift      # Photo library operations
├── Utils/
│   ├── DocumentPickerCoordinator.swift  # File import
│   └── ShareSheetHandler.swift          # Share sheet support
└── Assets.xcassets/          # App assets
```

## Usage

1. Launch the app
2. Select a video from your photo library or Files app
3. Choose compression quality (Low, Medium, High)
4. Tap "Start Compression"
5. Preview the compressed video
6. Save to library (with optional original deletion)

## Technical Details

- Uses `AVAssetExportSession` for video compression
- Supports H.264 codec with configurable bitrate
- Preserves video metadata including creation date, location, etc.
- Implements Photos framework for library access
- Supports document types: `.video`, `.mpeg4Movie`, `.quickTimeMovie`

## License

MIT License - See LICENSE file for details
