//
//  SettingsView.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $app.theme.schemeChoice) {
                        ForEach(ColorSchemeChoice.allCases) { c in
                            Text(c.rawValue.capitalized).tag(c)
                        }
                    }

                    Picker("Accent", selection: $app.theme.accentChoice) {
                        ForEach(AccentChoice.allCases) { a in
                            Text(a.label).tag(a)
                        }
                    }
                }

                Section("Accessibility") {
                    Text("Uses system Dynamic Type, high-contrast friendly colors, and clear hierarchy.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("About") {
                    Text("CampusEats — Food Ordering & Delivery")
                    Text("Weather: Open-Meteo (display only)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Testing (Debug)") {
                    Stepper("Timer Speed: \(app.debugSpeedMultiplier)x",
                            value: $app.debugSpeedMultiplier,
                            in: 1...240)

                    Button("Set 120x") { app.debugSpeedMultiplier = 120 }
                        .buttonStyle(.borderedProminent)

                    Text("Speeds up ETA countdown for demos. 120x ≈ 2 minutes per second.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

            }
            .navigationTitle("Settings")
        }
    }
}
