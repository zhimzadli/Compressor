//
//  SettingsView.swift
//  Kompresso
//
//  Settings view with light theme toggle and haptic feedback option
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settingsManager: SettingsManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Appearance")) {
                    Toggle("Light Theme", isOn: $settingsManager.isLightTheme)
                        .onChange(of: settingsManager.isLightTheme) { _ in
                            settingsManager.triggerHaptic(.light)
                        }
                }
                
                Section(header: Text("Feedback")) {
                    Toggle("Disable Haptic Feedback", isOn: $settingsManager.disableHaptics)
                }
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("App Size")
                        Spacer()
                        Text("9 MB")
                            .foregroundColor(.green)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Kompresso")
                            .font(.headline)
                        Text("A fully native video compression app for iOS using Apple's optimized AVFoundation.\n\n• No ads\n• 100% local processing\n• Preserves metadata\n• Share sheet integration")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        settingsManager.triggerHaptic(.light)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsManager.shared)
}
