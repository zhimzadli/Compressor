//
//  SettingsManager.swift
//  Kompresso
//
//  Manages app settings including light theme and haptic feedback preferences
//

import Foundation
import Combine

class SettingsManager: ObservableObject {
    static let shared = SettingsManager()
    
    @Published var isLightTheme: Bool {
        didSet {
            UserDefaults.standard.set(isLightTheme, forKey: "isLightTheme")
        }
    }
    
    @Published var disableHaptics: Bool {
        didSet {
            UserDefaults.standard.set(disableHaptics, forKey: "disableHaptics")
        }
    }
    
    private init() {
        self.isLightTheme = UserDefaults.standard.object(forKey: "isLightTheme") as? Bool ?? false
        self.disableHaptics = UserDefaults.standard.object(forKey: "disableHaptics") as? Bool ?? false
    }
    
    func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        guard !disableHaptics else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
}
