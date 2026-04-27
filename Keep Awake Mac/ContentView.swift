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
                Text("Keep Mac Awake")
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
                        Text(mouseMover.isActive ? "Durdur" : "Başlat")
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .tint(mouseMover.isActive ? .red : .accentColor)

                // MARK: - Interval Input
                VStack(alignment: .leading, spacing: 6) {
                    Text("Hareket aralığı")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack {
                        TextField("", value: $mouseMover.intervalMinutes, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 56)
                            .multilineTextAlignment(.center)
                            .onChange(of: mouseMover.intervalMinutes) { _, newValue in
                                if newValue < 1 { mouseMover.intervalMinutes = 1 }
                                if newValue > 120 { mouseMover.intervalMinutes = 120 }
                            }
                        Text("dakika")
                            .font(.callout)
                            .foregroundColor(.secondary)
                        Spacer()
                        Stepper("", value: $mouseMover.intervalMinutes, in: 1...120)
                            .labelsHidden()
                    }
                }

                // MARK: - Launch at login
                Toggle(isOn: $launchAtLogin.isEnabled) {
                    Text("Mac açılınca otomatik başlat")
                        .font(.callout)
                }
                .toggleStyle(.switch)
                .controlSize(.small)
            }
            .padding()

            Divider()

            // MARK: - Stats
            VStack(alignment: .leading, spacing: 8) {
                Text("İstatistikler")
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack {
                    Text("Toplam hareket:")
                        .font(.callout)
                    Spacer()
                    Text("\(mouseMover.totalMoves)")
                        .font(.callout)
                        .fontWeight(.medium)
                        .monospacedDigit()
                }

                HStack(alignment: .top) {
                    Text("Son hareket:")
                        .font(.callout)
                    Spacer()
                    Text(lastMoveText)
                        .font(.callout)
                        .fontWeight(.medium)
                        .multilineTextAlignment(.trailing)
                }

                Button(action: { mouseMover.resetStats() }) {
                    Text("Sıfırla")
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
                    Text("Çıkış")
                        .font(.caption)
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
        }
        .frame(width: 280)
        .alert("Accessibility İzni Gerekli", isPresented: $showAccessibilityAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text("Mouse imlecini hareket ettirmek için Sistem Ayarları → Gizlilik ve Güvenlik → Erişilebilirlik bölümünden Keep Awake Mac'e izin vermelisin. İzin verdikten sonra uygulamayı yeniden başlat.")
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
