//
//  Theme.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI
import Combine

enum ColorSchemeChoice: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }

    var override: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum AccentChoice: String, CaseIterable, Identifiable {
    case jade, tangerine, ocean, grape //pretty names
    var id: String { rawValue }

    var color: Color {
        switch self {
        case .jade: .green
        case .tangerine: .orange
        case .ocean: .blue
        case .grape: .purple
        }
    }

    var label: String {
        switch self {
        case .jade: "Jade"
        case .tangerine: "Tangerine"
        case .ocean: "Ocean"
        case .grape: "Grape"
        }
    }
}

@MainActor
final class ThemeManager: ObservableObject {
    @Published var schemeChoice: ColorSchemeChoice = .system
    @Published var accentChoice: AccentChoice = .jade

    var accentColor: Color { accentChoice.color }
    var colorSchemeOverride: ColorScheme? { schemeChoice.override }
}
