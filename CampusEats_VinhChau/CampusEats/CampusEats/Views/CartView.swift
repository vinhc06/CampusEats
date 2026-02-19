//
//  CartView.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var app: AppState
    @State private var showCheckout = false

    var body: some View {
        NavigationStack {
            Group {
                if app.cart.items.isEmpty {
                    EmptyState(title: "Your cart is empty",
                               subtitle: "Add items from the menu to get started.",
                               systemImage: "cart")
                    //empty cart display screen
                } else {
                    List {
                        Section("Items") {
                            ForEach(app.cart.items) { ci in
                                CartRow(cartItem: ci,
                                        onMinus: { adjust(ci, -1) },
                                        onPlus: { adjust(ci, +1) },
                                        onRemove: { app.cart.remove(id: ci.id) })
                            }
                        }

                        Section("Summary") {
                            MoneyRow(label: "Subtotal", amount: app.cart.subtotal)
                            MoneyRow(label: "Tax", amount: app.cart.tax)
                            MoneyRow(label: "Delivery fee", amount: app.cart.deliveryFee)
                            MoneyRow(label: "Total", amount: app.cart.total, bold: true)
                        }

                        Section {
                            Button {
                                showCheckout = true
                            } label: {
                                Text("Checkout")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .accessibilityIdentifier("checkoutButton")
                        }
                    }
                }
            }
            .navigationTitle("Cart")
            .sheet(isPresented: $showCheckout) {
                CheckoutView()
            }
        }
    }

    private func adjust(_ ci: CartItem, _ delta: Int) {
        let newQty = ci.quantity + delta
        app.cart.updateQuantity(id: ci.id, quantity: max(1, newQty))
    }
    //quantity adjustment
}
#Preview {
    CartView()
        .environmentObject(AppState())
}
