//
//  MenuItemView.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI

struct MenuItemView: View {
    @EnvironmentObject var app: AppState
    let item: MenuItem

    @State private var note: String = ""
    @State private var spice: SpiceLevel = .notSpicy
    @State private var includeUtensils: Bool = true

    @State private var flavor: DrinkFlavor = .jasmine
    @State private var ice: IceLevel = .regular
    @State private var sweet: SweetnessLevel = .hundred

    @State private var showAddedToast = false
    

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.name).font(.title2).bold()
                    Text(item.description).foregroundStyle(.secondary)
                    PricePill(price: item.price)
                }

                Divider()

                if item.category == .drinks {
                    drinkModifiers
                } else {
                    foodModifiers
                }

                commonNote

                Button {
                    app.addToCart(menuItem: item, customization: buildCustomization())
                    withAnimation { showAddedToast = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                        withAnimation { showAddedToast = false }
                    }
                } label: {
                    Text("Add to Cart")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("addToCartButton")

                if showAddedToast {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Added to cart")
                    }
                    .font(.subheadline)
                    .padding(10)
                    .frame(maxWidth: .infinity)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                }

                Spacer(minLength: 20)
            }
            .padding()
        }
        .navigationTitle(item.category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if item.category == .drinks, !allowedFlavors.contains(flavor) {
                flavor = allowedFlavors.first ?? .jasmine
            }
        }
    }

    private var foodModifiers: some View {
        VStack(alignment: .leading, spacing: 10) {
            if item.isSpiceEligible {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Spice Level").font(.headline)
                    Picker("Spice Level", selection: $spice) {
                        ForEach(SpiceLevel.allCases) { s in
                            HStack {
                                Text(s.rawValue)
                            }.tag(s)
                        }
                    }
                    .pickerStyle(.segmented)

                    PepperRow(level: spice)
                }
            }

            if item.isUtensilsEligible {
                Toggle(isOn: $includeUtensils) {
                    Label("Include utensils", systemImage: "fork.knife.circle")
                }
            }
        }
    }

    private var drinkModifiers: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Customize Drink").font(.headline)

            Picker("Flavor", selection: $flavor) {
                ForEach(allowedFlavors) { f in
                    Text(f.rawValue).tag(f)
                        .tag(f as DrinkFlavor)
                }
            }
            .pickerStyle(.menu)

            Picker("Ice", selection: $ice) {
                ForEach(IceLevel.allCases) { i in
                    Text(i.rawValue).tag(i)
                }
            }
            .pickerStyle(.segmented)

            Picker("Sweetness", selection: $sweet) {
                ForEach(SweetnessLevel.allCases) { s in
                    Text(s.rawValue).tag(s)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    private var allowedFlavors: [DrinkFlavor] {
        guard let type = item.drinkType else { return [.jasmine] }

        switch type {
        case .brewedTea:
            return [.black, .jasmine, .oolong]
        case .fruitTea:
            return [.strawberry, .mango, .peach, .lychee]
        case .milkTea:
            return [.brownSugar, .taro, .thai, .jasmine, .oolong]
        }
    }

    private var commonNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Note (allergies / requests)").font(.headline)
            TextField("e.g., no peanuts, extra napkins, sauce on side", text: $note, axis: .vertical)
                .textFieldStyle(.roundedBorder)
        }
    }

    private func buildCustomization() -> ItemCustomization {
        var c = ItemCustomization()
        c.note = note.trimmingCharacters(in: .whitespacesAndNewlines)

        if item.category == .drinks {
            c.drinkFlavor = flavor
            c.iceLevel = ice
            c.sweetnessLevel = sweet
        } else {
            if item.isSpiceEligible { c.spiceLevel = spice }
            if item.isUtensilsEligible { c.includeUtensils = includeUtensils }
        }
        return c
    }
}
