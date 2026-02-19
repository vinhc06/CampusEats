//
//  AppState.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var restaurant: Restaurant
    @Published var cart = Cart()
    @Published var order: Order? = nil
    @Published var theme: ThemeManager = .init()
    @Published var debugSpeedMultiplier: Int = 1   // 1x, 2x, etc.


    // Weather
    @Published var weatherState: Loadable<WeatherSnapshot> = .idle

    init() {
        self.restaurant = Restaurant.sample()
    }

    func addToCart(menuItem: MenuItem, customization: ItemCustomization) {
        cart.add(item: menuItem, customization: customization)
    }

    func placeOrder(address: Address, payment: PaymentInfo) {
        let now = Date()
        let startETA = etaBaselineSeconds(for: .received)
        //default fields for new order
        let newOrder = Order(
            id: UUID(),
            restaurantName: restaurant.name,
            createdAt: now,
            address: address,
            payment: payment,
            items: cart.items,
            subtotal: cart.subtotal,
            tax: cart.tax,
            deliveryFee: cart.deliveryFee,
            total: cart.total,
            status: .received,
            etaRemainingSeconds: startETA,
            etaLastUpdated: now
        )
        order = nil
        order = newOrder
        cart.clear()
    }

    func advanceOrderStatus() {
        guard var o = order else { return }
        let newStatus = o.status.next
        //advances
        o.status = newStatus
        
        // when status is advanced, ETA adjusts to status baseline accordingly
        o.etaRemainingSeconds = clampETA(for: newStatus, currentSeconds: o.etaRemainingSeconds)
        if newStatus == .delivered {
            o.etaRemainingSeconds = 0
        }
        o.etaLastUpdated = Date()
        order = o
    }

    func refreshETA() {
        guard var o = order else { return }
        guard o.status != .delivered else { return }

        let now = Date()
        let elapsed = Int(now.timeIntervalSince(o.etaLastUpdated))
        if elapsed > 0 {
            o.etaRemainingSeconds = max(0, o.etaRemainingSeconds - elapsed)
        }

        // clamp to baseline
        o.etaRemainingSeconds = clampETA(for: o.status, currentSeconds: o.etaRemainingSeconds)

        if o.status == .outForDelivery && o.etaRemainingSeconds == 0 {
            o.status = .delivered
        }

        o.etaLastUpdated = now
        order = o
    }


    func loadWeather() async {
        weatherState = .loading
        do {
            // Blacksburg coords
            let snapshot = try await WeatherService().fetchCurrent(lat: 37.2301, lon: -80.4151)
            weatherState = .loaded(snapshot)
        } catch {
            weatherState = .failed("Couldn’t load weather. Check internet and try again.")
        }
    }
    //sets baselines
    private func etaBaselineSeconds(for status: OrderStatus) -> Int {
        switch status {
        case .received: return 40 * 60
        case .preparing: return 28 * 60
        case .outForDelivery: return 12 * 60
        case .delivered: return 0
        }
    }

    private func clampETA(for status: OrderStatus, currentSeconds: Int) -> Int {
        // doesn't allow the ETA to be higher than the baseline
        min(currentSeconds, etaBaselineSeconds(for: status))
    }
    //automatic order advancing
    func tickETA(elapsedSeconds: Int) {
        guard var o = order else { return }
        guard o.status != .delivered else { return }

        o.etaRemainingSeconds = max(0, o.etaRemainingSeconds - elapsedSeconds)
        o.etaRemainingSeconds = clampETA(for: o.status, currentSeconds: o.etaRemainingSeconds)
        
        if o.status == .received && o.etaRemainingSeconds < 28*60 {
            o.status = .preparing
        }
        
        if o.status == .preparing && o.etaRemainingSeconds == 12*60 {
            o.status = .outForDelivery
        }
        
        if o.status != .delivered && o.etaRemainingSeconds == 0 {
            o.status = .delivered
        }

        o.etaLastUpdated = Date()
        order = o
    }
}
