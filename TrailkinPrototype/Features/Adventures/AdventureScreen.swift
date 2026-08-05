import SwiftUI

struct AdventureScreen: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    regionHeader
                    ForEach(GameContent.adventures) { adventure in
                        adventureCard(adventure)
                    }
                    winterHavenCard
                    if store.save.unallocatedDistanceMeters > 0 {
                        Label("\(store.save.unallocatedDistanceMeters / 1000, specifier: "%.1f") km safely banked for a future trail", systemImage: "banknote.fill")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    }
                }
                .padding()
            }
            .background(Color(red: 0.08, green: 0.12, blue: 0.15))
            .navigationTitle("Winterwilds")
        }
    }

    private var regionHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("First Region", systemImage: "snowflake")
                .font(.caption.bold()).foregroundStyle(TrailkinPalette.snow)
            Text(GameContent.winterwilds.description).font(.body)
            Text("Trails unlock in sequence. Completed routes remain replayable and can still yield discoveries.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .pixelPanel()
    }

    private func adventureCard(_ adventure: AdventureDefinition) -> some View {
        let progress = store.save.adventureProgress.first(where: { $0.adventureID == adventure.id }) ?? AdventureProgress(adventureID: adventure.id)
        let status: String = if !progress.unlocked { "Locked" }
            else if progress.active { "Active" }
            else if progress.completionCount > 0 { "Complete • Replay available" }
            else { "Available" }
        let visibleItems = adventure.possibleDiscoveries.filter { itemID in
            GameContent.item(itemID).rarity != .rare || store.save.inventoryQuantity(itemID) > 0
        }

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(adventure.name).font(.headline)
                    Text(status).font(.caption.bold())
                }
                Spacer()
                Image(systemName: statusIcon(progress))
                    .accessibilityHidden(true)
            }
            Text(adventure.description).font(.subheadline).foregroundStyle(.secondary)
            ProgressView(value: min(progress.accumulatedDistanceMeters, adventure.requiredDistanceMeters), total: adventure.requiredDistanceMeters)
            Text("\(progress.accumulatedDistanceMeters / 1000, specifier: "%.1f") / \(adventure.requiredDistanceMeters / 1000, specifier: "%.0f") km")
                .font(.caption.monospacedDigit())
            Label("Reward: \(GameContent.item(adventure.completionReward).name)", systemImage: progress.firstCompletionRewardClaimed ? "checkmark.seal.fill" : "scroll.fill")
                .font(.caption)
            Text("Possible: \(visibleItems.map { GameContent.item($0).name }.joined(separator: ", "))\(visibleItems.count < adventure.possibleDiscoveries.count ? ", and a hidden rare find" : "")")
                .font(.caption2).foregroundStyle(.secondary)
            if progress.unlocked && !progress.active {
                Button(progress.completionCount > 0 ? "Replay This Trail" : "Make Active") {
                    store.activateAdventure(adventure.id)
                }
                .buttonStyle(.borderedProminent)
                .tint(TrailkinPalette.moss)
                .accessibilityLabel("\(progress.completionCount > 0 ? "Replay" : "Activate") \(adventure.name)")
            }
        }
        .pixelPanel()
        .opacity(progress.unlocked ? 1 : 0.58)
        .accessibilityElement(children: .contain)
    }

    private var winterHavenCard: some View {
        let unlocked = store.save.unlockedHomeAreas.contains(.winterHaven)
        return HStack(spacing: 14) {
            Image(systemName: unlocked ? "snowflake.circle.fill" : "lock.fill").font(.largeTitle)
            VStack(alignment: .leading) {
                Text("Winter Haven").font(.headline)
                Text(unlocked ? "Home-area expansion unlocked" : "Complete every Winterwilds trail to unlock")
                    .font(.caption)
            }
        }
        .foregroundStyle(unlocked ? TrailkinPalette.snow : .secondary)
        .pixelPanel()
    }

    private func statusIcon(_ progress: AdventureProgress) -> String {
        if !progress.unlocked { return "lock.fill" }
        if progress.active { return "figure.walk.motion" }
        if progress.completionCount > 0 { return "checkmark.seal.fill" }
        return "circle.dashed"
    }
}

