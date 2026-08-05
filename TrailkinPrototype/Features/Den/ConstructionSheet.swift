import SwiftUI

struct ConstructionSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if let definition = store.selectedDenObject {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            placeholderPreview(definition)
                            Text(definition.description).font(.body)
                            Divider()
                            if isBuilt(definition.id) {
                                Label("Built and equipped in \(zoneName(definition.zone))", systemImage: "checkmark.seal.fill")
                                    .font(.headline).foregroundStyle(.green)
                                Text("This zone has one equipped object. Upgrade paths are ready to expand in a later content pass.")
                                    .font(.footnote).foregroundStyle(.secondary)
                            } else {
                                costSection(definition)
                                if let blueprint = definition.requiredBlueprintID {
                                    let unlocked = store.save.blueprintUnlocks.contains(blueprint)
                                    Label(
                                        unlocked ? "Blueprint discovered" : "Requires \(GameContent.item(blueprint).name)",
                                        systemImage: unlocked ? "scroll.fill" : "lock.fill"
                                    )
                                    .foregroundStyle(unlocked ? .green : .orange)
                                }
                                Button("Build \(definition.name)") { store.constructSelectedObject() }
                                    .buttonStyle(.borderedProminent)
                                    .tint(TrailkinPalette.moss)
                                    .disabled(!canBuild(definition))
                                    .accessibilityHint(canBuild(definition) ? "Spends the listed materials and adds this object to the den" : lockedReason(definition))
                                if !canBuild(definition) {
                                    Text(lockedReason(definition)).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding()
                    }
                    .navigationTitle(definition.name)
                } else {
                    ContentUnavailableView("No den zone selected", systemImage: "square.dashed")
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }

    private func placeholderPreview(_ definition: DenObjectDefinition) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon(for: definition.zone)).font(.system(size: 52)).foregroundStyle(TrailkinPalette.gold)
            Text(definition.placeholderAppearance.capitalized).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 130)
        .background(TrailkinPalette.bark.opacity(0.7))
        .overlay(Rectangle().stroke(TrailkinPalette.gold.opacity(0.7), lineWidth: 3))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Placeholder preview: \(definition.placeholderAppearance)")
    }

    private func costSection(_ definition: DenObjectDefinition) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Construction Cost").font(.headline)
            ForEach(definition.constructionCost, id: \.itemID) { cost in
                let owned = store.save.inventoryQuantity(cost.itemID)
                let enough = owned >= cost.quantity
                HStack {
                    Text(GameContent.item(cost.itemID).placeholderSymbol)
                    Text(GameContent.item(cost.itemID).name)
                    Spacer()
                    Text("\(owned) / \(cost.quantity)").monospacedDigit()
                    Image(systemName: enough ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .foregroundStyle(enough ? .green : .orange)
                        .accessibilityLabel(enough ? "Enough" : "Missing \(cost.quantity - owned)")
                }
            }
        }
    }

    private func canBuild(_ definition: DenObjectDefinition) -> Bool {
        !isBuilt(definition.id)
            && DenConstructionService.missingMaterials(for: definition, in: store.save).isEmpty
            && definition.requiredBlueprintID.map { store.save.blueprintUnlocks.contains($0) } != false
    }

    private func lockedReason(_ definition: DenObjectDefinition) -> String {
        if let blueprint = definition.requiredBlueprintID, !store.save.blueprintUnlocks.contains(blueprint) {
            return "Complete the matching adventure to discover the required blueprint."
        }
        let missing = DenConstructionService.missingMaterials(for: definition, in: store.save)
        if !missing.isEmpty {
            return "Keep exploring to find \(missing.map { "\($0.quantity) \(GameContent.item($0.itemID).name)" }.joined(separator: ", "))."
        }
        return "This object is already built."
    }

    private func isBuilt(_ id: DenObjectID) -> Bool {
        store.save.denObjects.first(where: { $0.objectID == id })?.built == true
    }

    private func zoneName(_ zone: DenZone) -> String { zone.rawValue.splitBeforeUppercase.joined(separator: " ").capitalized }

    private func icon(for zone: DenZone) -> String {
        switch zone {
        case .bedNook: "bed.double.fill"
        case .shelves: "books.vertical.fill"
        case .waterFeature: "drop.fill"
        case .workshop: "hammer.fill"
        case .storage: "shippingbox.fill"
        case .rug: "rectangle.fill"
        case .bowls: "circle.bottomhalf.filled"
        case .lanterns: "lightbulb.fill"
        case .companionArea: "pawprint.fill"
        case .trailEntrance: "signpost.right.fill"
        }
    }
}

private extension String {
    var splitBeforeUppercase: [String] {
        reduce(into: [""]) { result, character in
            if character.isUppercase { result.append(String(character)) }
            else { result[result.count - 1].append(character) }
        }
    }
}
