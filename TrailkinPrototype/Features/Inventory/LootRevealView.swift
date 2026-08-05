import SwiftUI

struct LootRevealView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var revealed = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.08, green: 0.16, blue: 0.2), TrailkinPalette.bark], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 22) {
                Text("Trail Discoveries").font(.largeTitle.bold())
                Text("\(store.save.pendingLoot.count) waiting to come home").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                if let loot = store.save.pendingLoot.first {
                    let item = GameContent.item(loot.itemID)
                    ZStack {
                        Rectangle().fill(TrailkinPalette.cream.opacity(0.13)).frame(width: 190, height: 190)
                            .overlay(Rectangle().stroke(TrailkinPalette.gold, lineWidth: 4))
                        if revealed {
                            VStack(spacing: 10) {
                                Text(item.placeholderSymbol).font(.system(size: 70).monospaced())
                                Text(item.name).font(.title2.bold())
                                Text(item.rarity.rawValue.uppercased()).font(.caption.bold()).foregroundStyle(rarityColor(item.rarity))
                                Text(GameContent.adventure(loot.sourceAdventureID).name).font(.caption2).foregroundStyle(.secondary)
                            }
                            .transition(.scale.combined(with: .opacity))
                        } else {
                            Text("?").font(.system(size: 80, weight: .black, design: .monospaced))
                        }
                    }
                    if revealed {
                        Button("Collect & Reveal Next") {
                            store.collectNextLoot()
                            revealed = false
                            if store.save.pendingLoot.isEmpty { dismiss() }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(TrailkinPalette.moss)
                    } else {
                        Button("Reveal") { withAnimation(.spring(response: 0.35)) { revealed = true } }
                            .buttonStyle(.borderedProminent)
                            .tint(TrailkinPalette.moss)
                    }
                } else {
                    Text("Everything is safely in your trail pack.")
                    Button("Return to the Den") { dismiss() }.buttonStyle(.borderedProminent)
                }
                Spacer()
                Button("Collect Everything") {
                    store.collectAllLoot()
                    dismiss()
                }
                .accessibilityHint("Skips the reveal and grants every pending discovery once")
            }
            .foregroundStyle(TrailkinPalette.cream)
            .padding(28)
        }
        .interactiveDismissDisabled()
    }

    private func rarityColor(_ rarity: ItemRarity) -> Color {
        switch rarity {
        case .common: .white
        case .uncommon: .mint
        case .rare: .cyan
        case .blueprint: TrailkinPalette.gold
        }
    }
}
