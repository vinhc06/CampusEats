//
//  CheckoutView.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI

struct CheckoutView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var app: AppState

    // pre-filled sample address
    @State private var name = "Vinh Chau"
    @State private var street = "123 Drillfield Dr"
    @State private var city = "Blacksburg"
    @State private var state = "VA"
    @State private var zip = "24060"

    @State private var cardName = "Vinh Chau"
    @State private var cardNumber = "4242 4242 4242 4242"

    // error handling demo
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Delivery Address") {
                    TextField("Full name", text: $name).accessibilityIdentifier("address_name")
                    TextField("Street", text: $street).accessibilityIdentifier("address_street")
                    HStack {
                        TextField("City", text: $city)
                        TextField("State", text: $state)
                            .frame(width: 60)
                        TextField("ZIP", text: $zip)
                            .keyboardType(.numberPad)
                            .frame(width: 90)
                    }
                }

                Section("Payment (Mock)") {
                    TextField("Name on card", text: $cardName).accessibilityIdentifier("payment_name")
                    TextField("Card number", text: $cardNumber).accessibilityIdentifier("payment_card")
                        .keyboardType(.numberPad)
                }

                Section {
                    Button {
                        submit()
                    } label: {
                        Text("Place Order")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("placeOrderButton")
                }

                Section("Order Total") {
                    MoneyRow(label: "Total", amount: app.cart.total, bold: true)
                }
            }
            .navigationTitle("Checkout")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
            //error handling functionality
            .alert("Can’t place order", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func submit() {
        // Intentional meaningful validation (for the demo “mistake”)
        let trimmedStreet = street.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedStreet.isEmpty {
            errorMessage = "Street address can’t be empty."
            showError = true
            return
        }
        if zip.count < 5 {
            errorMessage = "ZIP code looks too short."
            showError = true
            return
        }
        let digits = cardNumber.filter(\.isNumber)
        if digits.count < 12 {
            errorMessage = "Card number looks invalid. (Mock validation)"
            showError = true
            return
        }

        let address = Address(fullName: name, street: street, city: city, state: state, zip: zip)
        let payment = PaymentInfo(cardName: cardName, cardLast4: String(digits.suffix(4)))

        app.placeOrder(address: address, payment: payment)
        dismiss()
    }
}

#Preview {
    CheckoutView()
        .environmentObject(AppState())
}
