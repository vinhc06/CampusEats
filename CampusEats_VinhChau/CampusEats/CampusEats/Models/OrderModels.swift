//
//  OrderModels.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import Foundation

enum OrderStatus: String, CaseIterable, Identifiable, Codable {
    case received = "Received"
    case preparing = "Preparing"
    case outForDelivery = "Out for Delivery"
    case delivered = "Delivered"
    var id: String { rawValue }

    var next: OrderStatus {
        switch self {
        case .received: .preparing
        case .preparing: .outForDelivery
        case .outForDelivery: .delivered
        case .delivered: .delivered
        }
    }
}

struct Address: Codable, Equatable {
    var fullName: String
    var street: String
    var city: String
    var state: String
    var zip: String
}

struct PaymentInfo: Codable, Equatable {
    var cardName: String
    var cardLast4: String
}

struct Order: Identifiable, Codable, Equatable {
    var id: UUID
    var restaurantName: String
    var createdAt: Date
    var address: Address
    var payment: PaymentInfo
    var items: [CartItem]
    var subtotal: Decimal
    var tax: Decimal
    var deliveryFee: Decimal
    var total: Decimal
    var status: OrderStatus
    var etaRemainingSeconds: Int
    var etaLastUpdated: Date
}
