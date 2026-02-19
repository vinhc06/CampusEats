//
//  MenuModels.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import Foundation

enum MenuCategory: String, CaseIterable, Identifiable, Codable {
    case appetizer = "Appetizers"
    case entree = "Entrées"
    case dessert = "Desserts"
    case drinks = "Drinks"
    var id: String { rawValue }
}

enum DrinkType: String, CaseIterable, Identifiable, Codable {
    case brewedTea = "Brewed Tea"
    case fruitTea = "Fruit Tea"
    case milkTea = "Milk Tea"
    var id: String { rawValue }
}

struct Restaurant: Identifiable, Codable {
    let id: UUID
    let name: String
    let tagline: String

    static func sample() -> Restaurant {
        .init(id: UUID(), name: "CampusEats", tagline: "Chinese comfort food + bubble tea")
    }
}

struct MenuItem: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let category: MenuCategory
    let description: String
    let price: Decimal
    let isSpiceEligible: Bool
    let isUtensilsEligible: Bool
    let drinkType: DrinkType?

    static func sampleMenu() -> [MenuItem] {
        [
            // Appetizers (3)
            .init(id: UUID(), name: "Crispy Spring Rolls", category: .appetizer,
                  description: "Vegetable rolls with sweet chili dip.", price: 5.49,
                  isSpiceEligible: true, isUtensilsEligible: true, drinkType: nil),
            .init(id: UUID(), name: "Pork Dumplings", category: .appetizer,
                  description: "Pan-seared dumplings, soy-vinegar sauce.", price: 6.99,
                  isSpiceEligible: true, isUtensilsEligible: true, drinkType: nil),
            .init(id: UUID(), name: "Fried Calamari", category: .appetizer,
                  description: "Crispy fried battered squid.", price: 7.49,
                  isSpiceEligible: true, isUtensilsEligible: true, drinkType: nil),

            // Entrées (3)
            .init(id: UUID(), name: "General Tso’s Chicken", category: .entree,
                  description: "Crispy chicken, sweet-spicy glaze, broccoli.", price: 12.99,
                  isSpiceEligible: true, isUtensilsEligible: true, drinkType: nil),
            .init(id: UUID(), name: "Beef Chow Fun", category: .entree,
                  description: "Wide rice noodles, beef, bean sprouts, soy.", price: 13.49,
                  isSpiceEligible: true, isUtensilsEligible: true, drinkType: nil),
            .init(id: UUID(), name: "Mapo Tofu", category: .entree,
                  description: "Silky tofu, savory sauce, rice, scallion.", price: 11.99,
                  isSpiceEligible: true, isUtensilsEligible: true, drinkType: nil),

            // Desserts (3)
            .init(id: UUID(), name: "Mango Rice", category: .dessert,
                  description: "Creamy sticky rice with mango.", price: 4.99,
                  isSpiceEligible: false, isUtensilsEligible: false, drinkType: nil),
            .init(id: UUID(), name: "Sesame Balls", category: .dessert,
                  description: "Fried glutinous rice balls, red bean.", price: 5.49,
                  isSpiceEligible: false, isUtensilsEligible: false, drinkType: nil),
            .init(id: UUID(), name: "Egg Tarts (2)", category: .dessert,
                  description: "Flaky crust with silky custard.", price: 4.79,
                  isSpiceEligible: false, isUtensilsEligible: false, drinkType: nil),

            // Drinks (3)
            .init(id: UUID(), name: "Brewed Tea", category: .drinks,
                  description: "Classic tea.", price: 3.99,
                  isSpiceEligible: false, isUtensilsEligible: false, drinkType: .brewedTea),
            .init(id: UUID(), name: "Fruit Tea", category: .drinks,
                  description: "Fruit Flavored Teas", price: 5.49,
                  isSpiceEligible: false, isUtensilsEligible: false, drinkType: .fruitTea),
            .init(id: UUID(), name: "Milk Tea", category: .drinks,
                  description: "Rich milk tea", price: 5.99,
                  isSpiceEligible: false, isUtensilsEligible: false, drinkType: .milkTea)
        ]
    }
}
