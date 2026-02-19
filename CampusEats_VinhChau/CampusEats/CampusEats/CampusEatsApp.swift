//
//  CampusEatsApp.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI
import Combine

@main
struct CampusEatsApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .preferredColorScheme(appState.theme.colorSchemeOverride)
                .tint(appState.theme.accentColor)
        }
    }
}
