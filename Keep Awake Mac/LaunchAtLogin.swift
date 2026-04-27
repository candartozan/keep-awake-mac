//
//  LaunchAtLogin.swift
//  Keep Awake Mac
//
//  Created by Candar Tozan on 27.04.2026.
//

import Foundation
import ServiceManagement
import Combine

class LaunchAtLogin: ObservableObject {
    static let shared = LaunchAtLogin()

    @Published var isEnabled: Bool {
        didSet {
            setLaunchAtLogin(enabled: isEnabled)
        }
    }

    private init() {
        // Mevcut durumu oku
        if #available(macOS 13.0, *) {
            self.isEnabled = SMAppService.mainApp.status == .enabled
        } else {
            self.isEnabled = false
        }
    }

    private func setLaunchAtLogin(enabled: Bool) {
        guard #available(macOS 13.0, *) else {
            print("Launch at login requires macOS 13+")
            return
        }

        do {
            if enabled {
                if SMAppService.mainApp.status == .enabled {
                    return
                }
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Login item ayarlanamadı: \(error.localizedDescription)")
        }
    }

    func refresh() {
        if #available(macOS 13.0, *) {
            isEnabled = SMAppService.mainApp.status == .enabled
        }
    }
}
