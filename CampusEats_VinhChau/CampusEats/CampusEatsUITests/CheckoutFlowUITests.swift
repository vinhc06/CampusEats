//
//  CheckoutFlowUITests.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import XCTest

final class CheckoutFlowUITests: XCTestCase {

    func testCheckoutHappyPath() {
        let app = XCUIApplication()
        app.launch()

        // Menu tab
        app.tabBars.buttons["Menu"].tap()

        // Tap first entree (any is fine)
        let firstMenuItem = app.tables.cells.element(boundBy: 1)
        firstMenuItem.tap()

        // Add to cart
        app.buttons["addToCartButton"].tap()

        // Go to cart
        app.tabBars.buttons["Cart"].tap()
        app.buttons["checkoutButton"].tap()

        // Place order
        app.buttons["placeOrderButton"].tap()

        // Status tab should now show active order
        app.tabBars.buttons["Status"].tap()
        XCTAssertTrue(app.staticTexts["Order Status"].exists)
    }
}
