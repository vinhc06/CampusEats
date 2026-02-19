//
//  CartMathTests.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import XCTest
@testable import CampusEats

final class CartMathTests: XCTestCase {

    func testCartSubtotalTaxTotal() {
        let items = MenuItem.sampleMenu()
        let entree = items.first { $0.category == .entree }!
        let drink = items.first { $0.category == .drinks }!

        var cart = Cart()
        cart.taxRate = 0.10
        cart.deliveryFee = 2.00

        cart.add(item: entree, customization: .init(note: ""))
        cart.add(item: entree, customization: .init(note: "")) // qty 2
        cart.add(item: drink, customization: .init(note: "", drinkFlavor: .jasmine, iceLevel: .regular, sweetnessLevel: .hundred))

        // Subtotal
        let expectedSubtotal = (entree.price * 2) + drink.price
        XCTAssertEqual(cart.subtotal, expectedSubtotal)

        // Tax
        let expectedTax = (expectedSubtotal * 0.10).rounded2
        XCTAssertEqual(cart.tax, expectedTax)

        // Total includes delivery fee when not empty
        let expectedTotal = (expectedSubtotal + expectedTax + 2.00).rounded2
        XCTAssertEqual(cart.total, expectedTotal)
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
