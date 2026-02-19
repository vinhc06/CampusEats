//
//  OrderStatusView.swift
//  CampusEats
//
//  Created by CS3714 on 12/15/25.
//

import SwiftUI

struct OrderStatusView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        NavigationStack {
            Group {
                if let order = app.order {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            StatusHeader(order: order)

                            Timeline(status: order.status)

                            HStack(spacing: 10) {
                                Button {
                                    app.refreshETA()
                                } label: {
                                    Label("Refresh ETA", systemImage: "arrow.clockwise")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)

                                Button {
                                    app.advanceOrderStatus()
                                } label: {
                                    Label("Advance", systemImage: "chevron.forward")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .disabled(order.status == .delivered)
                            }

                            Divider()

                            Text("Items").font(.headline)
                            ForEach(order.items) { ci in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(ci.quantity)x \(ci.menuItem.name)").bold()
                                    Text(customizationSummary(ci))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 6)
                            }
                        }
                        //updates
                        .task(id: app.order?.id) {
                            while !Task.isCancelled {
                                try? await Task.sleep(nanoseconds: 1 * 1_000_000_000) // 1 sec real time
                                let speed = max(1, app.debugSpeedMultiplier)
                                app.tickETA(elapsedSeconds: 1 * speed) // 120x => subtract 120 sec per 1 sec
                            }
                        }
                        .padding()
                    }
                } else {
                    EmptyState(title: "No active order",
                               subtitle: "Place an order to track its status and ETA.",
                               systemImage: "clock")
                }
            }
            .navigationTitle("Status")
        }
    }

    private func customizationSummary(_ ci: CartItem) -> String {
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
