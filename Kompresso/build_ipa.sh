#!/bin/bash

# Kompresso IPA Build Script
# This script builds the Kompresso iOS app and creates an IPA file

set -e

echo "=========================================="
echo "Kompresso IPA Build Script"
echo "=========================================="

# Configuration
APP_NAME="Kompresso"
PROJECT_DIR="/workspace/Kompresso"
PROJECT_FILE="${PROJECT_DIR}/${APP_NAME}.xcodeproj"
BUILD_DIR="${PROJECT_DIR}/build"
IPA_DIR="${PROJECT_DIR}/ipa"
SCHEME="${APP_NAME}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Xcode is available
check_xcode() {
    if ! command -v xcodebuild &> /dev/null; then
        log_error "Xcode command line tools not found. Please install Xcode."
        exit 1
    fi
    log_info "Xcode found: $(xcodebuild -version | head -1)"
}

# Clean build directory
clean_build() {
    log_info "Cleaning build directory..."
    rm -rf "${BUILD_DIR}"
    mkdir -p "${BUILD_DIR}"
}

# Build the app
build_app() {
    log_info "Building ${APP_NAME}..."
    
    cd "${PROJECT_DIR}"
    
    xcodebuild \
        -project "${PROJECT_FILE}" \
        -scheme "${SCHEME}" \
        -configuration Release \
        -destination 'generic/platform=iOS' \
        -archivePath "${BUILD_DIR}/${APP_NAME}.xcarchive" \
        archive \
        SKIP_INSTALL=NO \
        BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
        CODE_SIGN_IDENTITY="" \
        CODE_SIGN_STYLE=Manual \
        DEVELOPMENT_TEAM="" \
        || {
            log_error "Build failed. See errors above."
            exit 1
        }
    
    log_info "Build completed successfully!"
}

# Create IPA from archive
create_ipa() {
    log_info "Creating IPA file..."
    
    mkdir -p "${IPA_DIR}"
    
    # Export IPA without signing (for development/testing)
    xcodebuild \
        -exportArchive \
        -archivePath "${BUILD_DIR}/${APP_NAME}.xcarchive" \
        -exportPath "${IPA_DIR}" \
        -exportOptionsPlist "${PROJECT_DIR}/ExportOptions.plist" \
        || {
            log_warn "IPA export with options failed, trying alternative method..."
            
            # Alternative: manually create IPA structure
            create_ipa_manual
            return
        }
    
    log_info "IPA created at: ${IPA_DIR}/${APP_NAME}.ipa"
}

# Manual IPA creation (fallback)
create_ipa_manual() {
    log_info "Creating IPA manually..."
    
    PAYLOAD_DIR="${BUILD_DIR}/Payload"
    APP_DIR="${PAYLOAD_DIR}/${APP_NAME}.app"
    
    mkdir -p "${PAYLOAD_DIR}"
    
    # Copy app bundle from archive
    cp -R "${BUILD_DIR}/${APP_NAME}.xcarchive/Products/Applications/${APP_NAME}.app" "${PAYLOAD_DIR}/"
    
    # Create IPA (which is just a zip file)
    cd "${BUILD_DIR}"
    zip -r "${IPA_DIR}/${APP_NAME}.ipa" "Payload"
    
    log_info "IPA created at: ${IPA_DIR}/${APP_NAME}.ipa"
}

# Create export options plist
create_export_plist() {
    log_info "Creating ExportOptions.plist..."
    
    cat > "${PROJECT_DIR}/ExportOptions.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>development</string>
    <key>teamID</key>
    <string></string>
    <key>uploadBitcode</key>
    <false/>
    <key>uploadSymbols</key>
    <true/>
    <key>signingStyle</key>
    <string>manual</string>
    <key>signingCertificate</key>
    <string></string>
    <key>provisioningProfiles</key>
    <dict/>
</dict>
</plist>
EOF
}

# Display build information
show_info() {
    echo ""
    echo "=========================================="
    echo "Build Information"
    echo "=========================================="
    echo "App Name: ${APP_NAME}"
    echo "Project: ${PROJECT_FILE}"
    echo "Build Directory: ${BUILD_DIR}"
    echo "IPA Output: ${IPA_DIR}"
    echo "=========================================="
    echo ""
}

# Main execution
main() {
    show_info
    
    log_info "Starting build process..."
    
    check_xcode
    clean_build
    create_export_plist
    build_app
    create_ipa
    
    echo ""
    log_info "=========================================="
    log_info "Build Complete!"
    log_info "=========================================="
    log_info "IPA file location: ${IPA_DIR}/${APP_NAME}.ipa"
    log_info ""
    log_info "To install on device:"
    log_info "  1. Connect your iOS device"
    log_info "  2. Use Xcode Organizer or:"
    log_info "     xcrun devicectl device install app --device <device-id> --app ${IPA_DIR}/${APP_NAME}.ipa"
    log_info ""
    log_info "Or use Apple Configurator 2 to install the IPA"
    log_info "=========================================="
}

# Run main function
main "$@"
