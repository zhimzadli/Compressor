# Kompresso - iOS Video Compression App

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

### Option 1: Build from Source

1. Clone the repository
2. Open `Kompresso.xcodeproj` in Xcode
3. Select your development team in the project settings
4. Build and run on your device or simulator

### Option 2: Build IPA File

```bash
cd /workspace/Kompresso
./build_ipa.sh
```

The IPA file will be created in the `ipa/` directory.

**Note**: You'll need a valid Apple Developer account and provisioning profile to install on a physical device.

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

## Security

See [SECURITY_ASSESSMENT.md](SECURITY_ASSESSMENT.md) for detailed security analysis and recommendations.

### Key Security Features

✅ No third-party dependencies (reduces supply chain attack surface)
✅ 100% local processing (no data leaves device)
✅ Proper permission requests for photo library access
✅ Security-scoped resource handling for file access
✅ No hardcoded secrets or API keys
✅ Modern Swift concurrency patterns

### Known Issues

See SECURITY_ASSESSMENT.md for details on:
- Temporary file handling improvements needed
- Input validation enhancements recommended
- Error handling improvements suggested

## Building IPA for Distribution

### Prerequisites

1. macOS with Xcode installed
2. Apple Developer account
3. Valid provisioning profile

### Steps

1. Run the build script:
   ```bash
   ./build_ipa.sh
   ```

2. The IPA will be located at `ipa/Kompresso.ipa`

3. Install using one of these methods:
   - **Xcode Organizer**: Window > Organizer > Archives > Distribute App
   - **Apple Configurator 2**: Drag and drop IPA onto connected device
   - **Command line**: 
     ```bash
     xcrun devicectl device install app --device <device-id> --app ipa/Kompresso.ipa
     ```

## Compression Quality Options

| Quality | Bitrate Multiplier | Description |
|---------|-------------------|-------------|
| Low     | 0.3               | Smallest file size, lower quality |
| Medium  | 0.5               | Balanced size and quality (default) |
| High    | 0.7               | Larger file size, best quality |

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Support

For issues and feature requests, please open an issue on GitHub.
