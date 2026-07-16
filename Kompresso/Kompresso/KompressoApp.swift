//
//  KompressoApp.swift
//  Kompresso
//
//  A fully native video compression app for iOS using Apple's optimized AVFoundation
//

import SwiftUI

@main
struct KompressoApp: App {
    @StateObject private var settingsManager = SettingsManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settingsManager)
        }
    }
}
