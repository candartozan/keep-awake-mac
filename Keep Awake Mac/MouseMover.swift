//
//  MouseMover.swift
//  Keep Awake Mac
//
//  Created by Candar Tozan on 27.04.2026.
//

import Foundation
import AppKit
import Combine

class MouseMover: ObservableObject {
    static let shared = MouseMover()

    // MARK: - Published State
    @Published var isActive: Bool = false
    @Published var intervalSeconds: Int {
        didSet {
            UserDefaults.standard.set(intervalSeconds, forKey: "intervalSeconds")
            if isActive {
                restartTimer()
            }
        }
    }
    @Published var totalMoves: Int {
        didSet {
            UserDefaults.standard.set(totalMoves, forKey: "totalMoves")
        }
    }
    @Published var lastMoveDate: Date? {
        didSet {
            if let date = lastMoveDate {
                UserDefaults.standard.set(date, forKey: "lastMoveDate")
            }
        }
    }
    @Published var startActiveOnLaunch: Bool {
        didSet {
            UserDefaults.standard.set(startActiveOnLaunch, forKey: "startActiveOnLaunch")
        }
    }

    // MARK: - Callbacks
    var onStatusChange: ((Bool) -> Void)?

    // MARK: - Private
    private var timer: Timer?

    private init() {
        // UserDefaults'tan kaydedilmiş değerleri yükle
        let savedInterval = UserDefaults.standard.integer(forKey: "intervalSeconds")
        self.intervalSeconds = savedInterval == 0 ? 240 : savedInterval

        self.totalMoves = UserDefaults.standard.integer(forKey: "totalMoves")
        self.lastMoveDate = UserDefaults.standard.object(forKey: "lastMoveDate") as? Date
        self.startActiveOnLaunch = UserDefaults.standard.bool(forKey: "startActiveOnLaunch")
    }

    // MARK: - Public Control

    func start() {
        guard !isActive else { return }

        // Accessibility izni kontrolü
        if !checkAccessibilityPermission() {
            requestAccessibilityPermission()
            return
        }

        isActive = true
        startTimer()
        onStatusChange?(true)
    }

    func stop() {
        guard isActive else { return }
        timer?.invalidate()
        timer = nil
        isActive = false
        onStatusChange?(false)
    }

    func toggle() {
        if isActive {
            stop()
        } else {
            start()
        }
    }

    // MARK: - Timer

    private func startTimer() {
        timer?.invalidate()
        let interval = TimeInterval(intervalSeconds)
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.performJiggle()
        }
        // Timer'ı RunLoop'a ekle ki UI bloklasa bile çalışsın
        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func restartTimer() {
        guard isActive else { return }
        startTimer()
    }

    // MARK: - Mouse Movement

    /// Mouse imlecini 1 piksel sağa kaydırıp hemen geri getirir.
    /// CGEvent.post ile gerçek bir mouseMoved event'i sistem seviyesinde tetiklenir,
    /// böylece Teams gibi uygulamalar "kullanıcı aktif" sinyalini alır.
    private func performJiggle() {
        let currentLocation = NSEvent.mouseLocation
        // NSEvent.mouseLocation Cocoa koordinat sisteminde (sol-alt origin),
        // CGEvent ise Quartz koordinat sisteminde (sol-üst origin) çalışır.
        // Ana ekranın yüksekliğine göre y'yi çevir.
        guard let mainScreen = NSScreen.screens.first else { return }
        let screenHeight = mainScreen.frame.height

        let cgCurrent = CGPoint(
            x: currentLocation.x,
            y: screenHeight - currentLocation.y
        )

        let cgMoved = CGPoint(
            x: cgCurrent.x + 1,
            y: cgCurrent.y
        )

        // 1. İmleci 1 piksel hareket ettir
        postMouseMoveEvent(to: cgMoved)

        // 2. Çok kısa gecikme sonra eski yerine geri getir
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            self.postMouseMoveEvent(to: cgCurrent)

            DispatchQueue.main.async {
                self.totalMoves += 1
                self.lastMoveDate = Date()
            }
        }
    }

    private func postMouseMoveEvent(to point: CGPoint) {
        guard let event = CGEvent(
            mouseEventSource: nil,
            mouseType: .mouseMoved,
            mouseCursorPosition: point,
            mouseButton: .left
        ) else {
            return
        }
        event.post(tap: .cghidEventTap)
    }

    // MARK: - Accessibility Permission

    func checkAccessibilityPermission() -> Bool {
        return AXIsProcessTrusted()
    }

    func requestAccessibilityPermission() {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options)
    }

    // MARK: - Stats Reset

    func resetStats() {
        totalMoves = 0
        lastMoveDate = nil
    }
}
