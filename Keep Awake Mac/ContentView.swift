//
//  ContentView.swift
//  Keep Awake Mac
//
//  Created by Candar Tozan on 27.04.2026.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var mouseMover: MouseMover
    @StateObject var launchAtLogin = LaunchAtLogin.shared
    @Bindable var localization = LocalizationManager.shared
    @State private var showAccessibilityAlert = false

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Header
            HStack {
                Image(mouseMover.isActive ? "bolt_filled" : "bolt")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(mouseMover.isActive ? .accentColor : .secondary)
                Text(L10n.appTitle)
                    .font(.headline)
                Spacer()
                Circle()
                    .fill(mouseMover.isActive ? Color.green : Color.gray)
                    .frame(width: 8, height: 8)
            }
            .padding()

            Divider()

            // MARK: - Toggle Button
            VStack(spacing: 12) {
                Button(action: {
                    if !mouseMover.checkAccessibilityPermission() && !mouseMover.isActive {
                        mouseMover.requestAccessibilityPermission()
                        showAccessibilityAlert = true
                    } else {
                        mouseMover.toggle()
                    }
                }) {
                    HStack {
                        Image(systemName: mouseMover.isActive ? "stop.fill" : "play.fill")
                        Text(mouseMover.isActive ? L10n.stop : L10n.start)
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .tint(mouseMover.isActive ? .red : .accentColor)

                // MARK: - Interval Input
                VStack(alignment: .leading, spacing: 6) {
                    Text(L10n.intervalLabel)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack {
                        TextField("", value: $mouseMover.intervalSeconds, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 56)
                            .multilineTextAlignment(.center)
                            .onChange(of: mouseMover.intervalSeconds) { _, newValue in
                                if newValue < 1 { mouseMover.intervalSeconds = 1 }
                                if newValue > 3600 { mouseMover.intervalSeconds = 3600 }
                            }
                        Text(L10n.seconds)
                            .font(.callout)
                            .foregroundColor(.secondary)
                        Spacer()
                        Stepper("", value: $mouseMover.intervalSeconds, in: 1...3600)
                            .labelsHidden()
                    }
                }

                // MARK: - Toggles
                VStack(spacing: 8) {
                    HStack {
                        Text(L10n.launchAtLogin)
                            .font(.callout)
                        Spacer()
                        Toggle("", isOn: $launchAtLogin.isEnabled)
                            .toggleStyle(.switch)
                            .controlSize(.small)
                            .labelsHidden()
                    }

                    HStack {
                        Text(L10n.startActiveOnLaunch)
                            .font(.callout)
                        Spacer()
                        Toggle("", isOn: $mouseMover.startActiveOnLaunch)
                            .toggleStyle(.switch)
                            .controlSize(.small)
                            .labelsHidden()
                    }

                    HStack {
                        Text(L10n.language)
                            .font(.callout)
                        Spacer()
                        Picker("", selection: $localization.currentLanguage) {
                            ForEach(AppLanguage.allCases) { lang in
                                Text(lang.displayName).tag(lang)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .controlSize(.small)
                        .fixedSize()
                    }
                }
            }
            .padding()

            Divider()

            // MARK: - Stats
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.statistics)
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack {
                    Text(L10n.totalMoves)
                        .font(.callout)
                    Spacer()
                    Text("\(mouseMover.totalMoves)")
                        .font(.callout)
                        .fontWeight(.medium)
                        .monospacedDigit()
                }

                HStack(alignment: .top) {
                    Text(L10n.lastMove)
                        .font(.callout)
                    Spacer()
                    Text(lastMoveText)
                        .font(.callout)
                        .fontWeight(.medium)
                        .multilineTextAlignment(.trailing)
                }

                Button(action: { mouseMover.resetStats() }) {
                    Text(L10n.reset)
                        .font(.caption)
                }
                .buttonStyle(.borderless)
                .controlSize(.small)
            }
            .padding()

            Divider()

            // MARK: - Footer
            HStack {
                Spacer()
                Button(action: { NSApplication.shared.terminate(nil) }) {
                    Text(L10n.quit)
                        .font(.caption)
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
        }
        .frame(width: 280)
        .alert(L10n.accessibilityAlertTitle, isPresented: $showAccessibilityAlert) {
            Button(L10n.ok, role: .cancel) { }
        } message: {
            Text(L10n.accessibilityAlertMessage)
        }
    }

    private var lastMoveText: String {
        guard let date = mouseMover.lastMoveDate else { return "—" }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: date)
    }
}

#Preview {
    ContentView()
        .environmentObject(MouseMover.shared)
}
