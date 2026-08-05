import SwiftUI

struct InventoryScreen: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            List {
                Section("Trail Materials") {
                    if materialEntries.isEmpty {
                        ContentUnavailableView("No discoveries yet", systemImage: "leaf", description: Text("Journeys along an active trail will bring materials home."))
                    }
                    ForEach(materialEntries) { entry in
                        let definition = GameContent.item(entry.itemID)
                        HStack(spacing: 14) {
                            Text(definition.placeholderSymbol)
                                .font(.title2.monospaced())
                                .frame(width: 38, height: 38)
                                .background(rarityColor(definition.rarity).opacity(0.25))
                                .overlay(Rectangle().stroke(rarityColor(definition.rarity), lineWidth: 2))
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(definition.name).font(.headline)
                                Text("\(definition.rarity.rawValue.capitalized) • \(definition.regionSource)").font(.caption).foregroundStyle(.secondary)
                                Text(definition.description).font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("×\(entry.quantity)").font(.headline.monospacedDigit())
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                Section("Permanent Blueprints") {
                    if store.save.blueprintUnlocks.isEmpty {
                        Text("Complete regional adventures to discover building plans.").foregroundStyle(.secondary)
                    }
                    ForEach(Array(store.save.blueprintUnlocks).sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { itemID in
                        let item = GameContent.item(itemID)
                        Label(item.name, systemImage: "scroll.fill")
                            .accessibilityLabel("Unlocked blueprint: \(item.name)")
                    }
                }
            }
            .navigationTitle("Trail Pack")
        }
    }

    private var materialEntries: [InventoryEntry] {
        store.save.inventory.filter { $0.quantity > 0 }.sorted { GameContent.item($0.itemID).name < GameContent.item($1.itemID).name }
    }

    private func rarityColor(_ rarity: ItemRarity) -> Color {
        switch rarity {
        case .common: .gray
        case .uncommon: .mint
        case .rare: .cyan
        case .blueprint: TrailkinPalette.gold
        }
    }
}

