//
//  RootView.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        TabView {
            MenuView()
                .tabItem { Label("Menu", systemImage: "fork.knife") }

            Group {
                CartView()
                    .tabItem { Label("Cart", systemImage: "cart") }
                    .modifier(CartBadge(count: app.cart.items.count))
            }

            OrderStatusView()
                .tabItem { Label("Status", systemImage: "clock.arrow.circlepath") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
        }
        .task {
            if case .idle = app.weatherState {
                await app.loadWeather()
            }
        }
    }
}
#Preview {
    RootView()
        .environmentObject(AppState())
}
