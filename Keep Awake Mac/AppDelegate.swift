//
//  AppDelegate.swift
//  Keep Awake Mac
//
//  Created by Candar Tozan on 27.04.2026.
//

import SwiftUI
import AppKit
import ServiceManagement

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    let mouseMover = MouseMover.shared
    private var eventMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menü bar ikonu oluştur
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = menuBarImage(named: "bolt")
            button.action = #selector(statusBarButtonClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.target = self
        }

        // Popover oluştur
        popover = NSPopover()
        popover.contentSize = NSSize(width: 280, height: 360)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(
            rootView: ContentView().environmentObject(mouseMover)
        )

        // Menü bar ikonunu durum değiştikçe güncelle
        mouseMover.onStatusChange = { [weak self] isActive in
            DispatchQueue.main.async {
                self?.updateMenuBarIcon(isActive: isActive)
            }
        }

        // Başlangıçta etkinleştir ayarı açıksa otomatik başlat
        if mouseMover.startActiveOnLaunch {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.mouseMover.start()
            }
        }
    }

    @objc func statusBarButtonClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }
        if event.type == .rightMouseUp {
            showPopover()
        } else {
            closePopover()
            mouseMover.toggle()
        }
    }

    private func showPopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            closePopover()
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.becomeKey()
            eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
                self?.closePopover()
            }
        }
    }

    private func closePopover() {
        popover.performClose(nil)
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }

    func updateMenuBarIcon(isActive: Bool) {
        guard let button = statusItem.button else { return }
        button.image = menuBarImage(named: isActive ? "bolt_filled" : "bolt")
    }

    private func menuBarImage(named name: String) -> NSImage? {
        guard let img = NSImage(named: name) else { return nil }
        img.size = NSSize(width: 18, height: 18)
        img.isTemplate = true
        return img
    }
}
