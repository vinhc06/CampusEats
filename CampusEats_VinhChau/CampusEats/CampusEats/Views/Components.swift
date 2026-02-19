//
//  Components.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI

struct MenuRow: View {
    let item: MenuItem
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name).font(.headline)
                Text(item.description).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            PricePill(price: item.price)
        }
        .padding(.vertical, 6)
    }
}

struct PricePill: View {
    let price: Decimal
    var body: some View {
        Text(price.asCurrency)
            .font(.subheadline).bold()
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.thinMaterial, in: Capsule())
    }
}

struct MoneyRow: View {
    let label: String
    let amount: Decimal
    var bold: Bool = false

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(amount.asCurrency)
                .fontWeight(bold ? .semibold : .regular)
        }
    }
}

struct CartBadge: ViewModifier {
    let count: Int
    func body(content: Content) -> some View {
        if count > 0 {
            content.badge(count)
        } else {
            content
        }
    }
}

struct CartRow: View {
    let cartItem: CartItem
    let onMinus: () -> Void
    let onPlus: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(cartItem.menuItem.name).bold()
                Spacer()
                Text(cartItem.lineTotal.asCurrency).bold()
            }

            Text(modifierSummary(cartItem))
                .font(.footnote)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Button(action: onMinus) { Image(systemName: "minus.circle") }
                    .buttonStyle(.borderless)
                Text("\(cartItem.quantity)").monospacedDigit()
                Button(action: onPlus) { Image(systemName: "plus.circle") }
                    .buttonStyle(.borderless)

                Spacer()

                Button(role: .destructive, action: onRemove) {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Remove item")
            }
        }
        .padding(.vertical, 6)
    }

    private func modifierSummary(_ ci: CartItem) -> String {
        var parts: [String] = []
        if let s = ci.customization.spiceLevel { parts.append("Spice: \(s.rawValue)") }
        if let u = ci.customization.includeUtensils { parts.append(u ? "Utensils: Yes" : "Utensils: No") }
        if let f = ci.customization.drinkFlavor { parts.append("Flavor: \(f.rawValue)") }
        if let i = ci.customization.iceLevel { parts.append("Ice: \(i.rawValue)") }
        if let sw = ci.customization.sweetnessLevel { parts.append("Sweet: \(sw.rawValue)") }
        if !ci.customization.note.isEmpty { parts.append("Note: \(ci.customization.note)") }
        return parts.isEmpty ? "No modifiers" : parts.joined(separator: " • ")
    }
}

struct PepperRow: View {
    let level: SpiceLevel
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { idx in
                Image(systemName: idx < level.pepperCount ? "flame.fill" : "flame")
                    .accessibilityHidden(true)
            }
            Text(level.rawValue)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}

struct EmptyState: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text(title).font(.headline)
            Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct WeatherCard: View {
    let loadable: Loadable<WeatherSnapshot>
    let retry: () -> Void

    var body: some View {
        Group {
            switch loadable {
            case .idle, .loading:
                HStack {
                    ProgressView()
                    Text("Loading weather…").foregroundStyle(.secondary)
                }
                .padding(12)
            case .failed(let msg):
                VStack(alignment: .leading, spacing: 8) {
                    Text("Weather unavailable").bold()
                    Text(msg).font(.footnote).foregroundStyle(.secondary)
                    Button("Retry", action: retry)
                }
                .padding(12)
            case .loaded(let w):
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Weather").bold()
                        Text("\(Int(w.temperatureF.rounded()))°F • Wind \(Int(w.windMph.rounded())) mph")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "cloud.sun")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
            }
        }
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct StatusHeader: View {
    let order: Order
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(order.restaurantName).font(.title3).bold()
            let minutes = Int(ceil(Double(order.etaRemainingSeconds) / 60.0))
            Text(order.status == .delivered ? "Delivered" : "ETA: \(minutes) min")
                .font(.headline)
            Text("Total: \(order.total.asCurrency)")
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct Timeline: View {
    let status: OrderStatus
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Order Status").font(.headline)
            ForEach(OrderStatus.allCases) { s in
                HStack(spacing: 10) {
                    Image(systemName: icon(for: s))
                        .foregroundStyle(s == status || isComplete(s) ? .primary : .secondary)
                    Text(s.rawValue)
                        .fontWeight(s == status ? .semibold : .regular)
                        .foregroundStyle(s == status || isComplete(s) ? .primary : .secondary)
                    Spacer()
                    if isComplete(s) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func icon(for s: OrderStatus) -> String {
        switch s {
        case .received: "tray.fill"
        case .preparing: "flame.fill"
        case .outForDelivery: "bicycle"
        case .delivered: "house.fill"
        }
    }

    private func isComplete(_ s: OrderStatus) -> Bool {
        let order = OrderStatus.allCases
        guard let cur = order.firstIndex(of: status),
              let idx = order.firstIndex(of: s) else { return false }
        return idx < cur
    }
}

private extension Decimal {
    var asCurrency: String {
        let ns = self as NSDecimalNumber
        let f = NumberFormatter()
        f.numberStyle = .currency
        return f.string(from: ns) ?? "$0.00"
    }
}
