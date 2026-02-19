//
//  CartModels.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import Foundation

enum SpiceLevel: String, CaseIterable, Identifiable, Codable {
    case notSpicy = "Not Spicy"
    case mild = "Mild"
    case spicy = "Spicy"
    case verySpicy = "Very Spicy"
    var id: String { rawValue }

    var pepperCount: Int {
        switch self {
        case .notSpicy: 0
        case .mild: 1
        case .spicy: 2
        case .verySpicy: 3
        }
    }
}

enum IceLevel: String, CaseIterable, Identifiable, Codable {
    case noIce = "No Ice"
    case less = "Less"
    case regular = "Regular"
    case extra = "Extra"
    var id: String { rawValue }
}

enum SweetnessLevel: String, CaseIterable, Identifiable, Codable {
    case zero = "0%"
    case twentyFive = "25%"
    case fifty = "50%"
    case seventyFive = "75%"
    case hundred = "100%"
    var id: String { rawValue }
}

enum DrinkFlavor: String, CaseIterable, Identifiable, Codable {
    
    //Brewed
    case black = "Black"
    case jasmine = "Jasmine"
    case oolong = "Oolong"
    
    //Fruit
    case lychee = "Lychee"
    case peach = "Peach"
    case mango = "Mango"
    case strawberry = "Strawberry"
    var id: String { rawValue }
    
    //Milk
    case brownSugar = "Brown Sugar"
    case taro = "Taro"
    case thai = "Thai"
}

struct ItemCustomization: Codable, Equatable {
    // Common
    var note: String = ""

    // Appetizer/Entree
    var spiceLevel: SpiceLevel? = nil
    var includeUtensils: Bool? = nil

    // Drinks
    var drinkFlavor: DrinkFlavor? = nil
    var iceLevel: IceLevel? = nil
    var sweetnessLevel: SweetnessLevel? = nil
}

struct CartItem: Identifiable, Codable, Equatable {
    let id: UUID
    let menuItem: MenuItem
    var quantity: Int
    var customization: ItemCustomization

    var lineTotal: Decimal {
        menuItem.price * Decimal(quantity)
    }
}

struct Cart: Codable {
    private(set) var items: [CartItem] = []

    // tweakable constants
    var taxRate: Decimal = 0.063
    var deliveryFee: Decimal = 2.99

    mutating func add(item: MenuItem, customization: ItemCustomization) {
        if let idx = items.firstIndex(where: { $0.menuItem.id == item.id && $0.customization == customization }) {
            items[idx].quantity += 1
        } else {
            items.append(.init(id: UUID(), menuItem: item, quantity: 1, customization: customization))
        }
    }

    mutating func updateQuantity(id: UUID, quantity: Int) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].quantity = max(1, quantity)
    }
    //remove items
    mutating func remove(id: UUID) {
        items.removeAll { $0.id == id }
    }

    mutating func clear() { items = [] }

    var subtotal: Decimal {
        items.reduce(0) { $0 + $1.lineTotal }
    }

    var tax: Decimal {
        (subtotal * taxRate).rounded2
    }

    var total: Decimal {
        (subtotal + tax + (items.isEmpty ? 0 : deliveryFee)).rounded2
    }
}

private extension Decimal {
    var rounded2: Decimal {
        var x = self
        var r = Decimal()
        NSDecimalRound(&r, &x, 2, .bankers)
        return r
    }
}
