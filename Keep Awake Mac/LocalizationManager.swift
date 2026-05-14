//
//  LocalizationManager.swift
//  Keep Awake Mac
//
//  Created by Candar Tozan on 14.05.2026.
//

import Foundation
import SwiftUI
import Observation

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case turkish = "tr"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .turkish: return "Türkçe"
        }
    }
}

// MARK: - Localization Keys
enum L10n {
    // Header
    static var appTitle: String { LocalizationManager.shared.localized("app_title") }

    // Toggle Button
    static var stop: String { LocalizationManager.shared.localized("stop") }
    static var start: String { LocalizationManager.shared.localized("start") }

    // Interval
    static var intervalLabel: String { LocalizationManager.shared.localized("interval_label") }
    static var seconds: String { LocalizationManager.shared.localized("seconds") }

    // Toggles
    static var launchAtLogin: String { LocalizationManager.shared.localized("launch_at_login") }
    static var startActiveOnLaunch: String { LocalizationManager.shared.localized("start_active_on_launch") }

    // Stats
    static var statistics: String { LocalizationManager.shared.localized("statistics") }
    static var totalMoves: String { LocalizationManager.shared.localized("total_moves") }
    static var lastMove: String { LocalizationManager.shared.localized("last_move") }
    static var reset: String { LocalizationManager.shared.localized("reset") }

    // Footer
    static var quit: String { LocalizationManager.shared.localized("quit") }

    // Alert
    static var accessibilityAlertTitle: String { LocalizationManager.shared.localized("accessibility_alert_title") }
    static var accessibilityAlertMessage: String { LocalizationManager.shared.localized("accessibility_alert_message") }
    static var ok: String { LocalizationManager.shared.localized("ok") }

    // Language
    static var language: String { LocalizationManager.shared.localized("language") }
}

@Observable
class LocalizationManager {
    static let shared = LocalizationManager()

    var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "appLanguage")
        }
    }

    private let strings: [String: [AppLanguage: String]] = [
        // Header
        "app_title": [
            .english: "Keep Mac Awake",
            .turkish: "Keep Mac Awake"
        ],

        // Toggle Button
        "stop": [
            .english: "Stop",
            .turkish: "Durdur"
        ],
        "start": [
            .english: "Start",
            .turkish: "Başlat"
        ],

        // Interval
        "interval_label": [
            .english: "Move interval (seconds)",
            .turkish: "Hareket aralığı (saniye)"
        ],
        "seconds": [
            .english: "seconds",
            .turkish: "saniye"
        ],

        // Toggles
        "launch_at_login": [
            .english: "Launch at login",
            .turkish: "Mac açılınca otomatik başlat"
        ],
        "start_active_on_launch": [
            .english: "Start active on launch",
            .turkish: "Başlangıçta etkinleştir"
        ],

        // Stats
        "statistics": [
            .english: "Statistics",
            .turkish: "İstatistikler"
        ],
        "total_moves": [
            .english: "Total moves:",
            .turkish: "Toplam hareket:"
        ],
        "last_move": [
            .english: "Last move:",
            .turkish: "Son hareket:"
        ],
        "reset": [
            .english: "Reset",
            .turkish: "Sıfırla"
        ],

        // Footer
        "quit": [
            .english: "Quit",
            .turkish: "Çıkış"
        ],

        // Alert
        "accessibility_alert_title": [
            .english: "Accessibility Permission Required",
            .turkish: "Accessibility İzni Gerekli"
        ],
        "accessibility_alert_message": [
            .english: "To move the mouse cursor, you need to grant permission in System Settings → Privacy & Security → Accessibility for Keep Awake Mac. Restart the app after granting permission.",
            .turkish: "Mouse imlecini hareket ettirmek için Sistem Ayarları → Gizlilik ve Güvenlik → Erişilebilirlik bölümünden Keep Awake Mac'e izin vermelisin. İzin verdikten sonra uygulamayı yeniden başlat."
        ],
        "ok": [
            .english: "OK",
            .turkish: "Tamam"
        ],

        // Language
        "language": [
            .english: "Language",
            .turkish: "Dil"
        ]
    ]

    private init() {
        // Kaydedilmiş dil varsa onu kullan
        if let savedLanguage = UserDefaults.standard.string(forKey: "appLanguage"),
           let language = AppLanguage(rawValue: savedLanguage) {
            self.currentLanguage = language
        } else {
            // Sistem dilini kontrol et
            let preferredLanguage = Locale.preferredLanguages.first ?? "en"
            if preferredLanguage.hasPrefix("tr") {
                self.currentLanguage = .turkish
            } else {
                self.currentLanguage = .english
            }
        }
    }

    func localized(_ key: String) -> String {
        return strings[key]?[currentLanguage] ?? strings[key]?[.english] ?? key
    }
}
