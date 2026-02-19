//
//  MenuView.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI

struct MenuView: View {
    @EnvironmentObject var app: AppState

    private var menu: [MenuItem] { MenuItem.sampleMenu() }

    var body: some View {
        NavigationStack {
            List {
                headerSection
                ForEach(MenuCategory.allCases) { cat in
                    Section(cat.rawValue) {
                        ForEach(menu.filter { $0.category == cat }) { item in
                            NavigationLink {
                                MenuItemView(item: item)
                            } label: {
                                MenuRow(item: item)
                            }
                            .accessibilityIdentifier("menuItem_\(item.name)")
                        }
                    }
                }
            }
            .navigationTitle(app.restaurant.name)
        }
    }

    private var headerSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                Text(app.restaurant.tagline)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                WeatherCard(loadable: app.weatherState) {
                    Task { await app.loadWeather() }
                }
            }
            .padding(.vertical, 6)
        }
    }
}
#Preview {
    MenuView()
        .environmentObject(AppState())
}
