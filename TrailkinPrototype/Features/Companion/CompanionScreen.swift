import SwiftUI

struct CompanionScreen: View {
    @Environment(AppStore.self) private var store
    @State private var isRenaming = false
    @State private var draftName = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    SipoPortrait(size: 180)
                    VStack(spacing: 4) {
                        HStack {
                            Text(store.save.playerCompanion.customName).font(.largeTitle.bold())
                            Button("Rename", systemImage: "pencil") {
                                draftName = store.save.playerCompanion.customName
                                isRenaming = true
                            }
                            .labelStyle(.iconOnly)
                            .accessibilityLabel("Rename companion")
                        }
                        Text("Bond \(store.save.playerCompanion.visibleBondLevel) of 20 — \(store.save.playerCompanion.currentBondTitle)")
                            .font(.headline).foregroundStyle(TrailkinPalette.gold)
                        if store.save.playerCompanion.visibleBondLevel == 20 {
                            Text("Your bond continues to grow.").font(.subheadline).foregroundStyle(.secondary)
                        } else {
                            ProgressView(value: levelProgress)
                                .frame(maxWidth: 280)
                            Text("\(pointsToNextLevel) Bond points to the next level")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Text("Lifetime Bond points: \(store.save.playerCompanion.totalBondPoints)")
                            .font(.caption.monospacedDigit())
                    }
                    .pixelPanel()

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Bond never decreases", systemImage: "heart.fill").font(.headline)
                        Text("Time on the trail and adventures completed together deepen your friendship. There is no hunger, neglect, or missed-day penalty.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    .pixelPanel()

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Reactions & Keepsakes").font(.headline)
                        ForEach(GameContent.bondRewards) { reward in
                            HStack {
                                Image(systemName: store.save.playerCompanion.visibleBondLevel >= reward.level ? "checkmark.circle.fill" : "lock.circle")
                                VStack(alignment: .leading) {
                                    Text("Bond \(reward.level): \(reward.title)").font(.subheadline.bold())
                                    Text(reward.description).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .pixelPanel()
                }
                .padding()
            }
            .background(Color(red: 0.08, green: 0.12, blue: 0.12))
            .navigationTitle("Companion")
            .alert("Rename Companion", isPresented: $isRenaming) {
                TextField("Name", text: $draftName)
                Button("Cancel", role: .cancel) {}
                Button("Save") { store.renameCompanion(draftName) }
            }
        }
    }

    private var levelProgress: Double {
        Double(store.save.playerCompanion.totalBondPoints % BondProgressionService.pointsPerLevel) / Double(BondProgressionService.pointsPerLevel)
    }

    private var pointsToNextLevel: Int {
        BondProgressionService.pointsPerLevel - store.save.playerCompanion.totalBondPoints % BondProgressionService.pointsPerLevel
    }
}

