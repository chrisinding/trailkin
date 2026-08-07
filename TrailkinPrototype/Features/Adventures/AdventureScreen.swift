import SwiftUI
import SpriteKit

struct AdventureScreen: View {
    @Environment(AppStore.self) private var store
    @State private var scene = WorldMapScene()
    @State private var selectedRegion: RegionSelection?
    @State private var showWinterwildsRoute = false

    private let onReturnToDen: () -> Void

    init(onReturnToDen: @escaping () -> Void = {}) {
        self.onReturnToDen = onReturnToDen
        _showWinterwildsRoute = State(
            initialValue: ProcessInfo.processInfo.arguments.contains("-OpenWinterwildsMap")
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SpriteView(scene: scene, options: [.allowsTransparency])
                    .ignoresSafeArea(edges: .horizontal)
                    .accessibilityLabel("Fantasy world map centered on Hearthwood")
                    .accessibilityHint("Pan the map visually or use the Regions menu for accessible destinations")

                VStack(spacing: 10) {
                    worldHeader
                    Spacer()
                    worldControls
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .background(Color(red: 0.06, green: 0.11, blue: 0.14))
            .trailkinMapNavigationHidden()
            .navigationDestination(isPresented: $showWinterwildsRoute) {
                WinterwildsRouteMapView()
            }
        }
        .onAppear {
            scene.scaleMode = .resizeFill
            scene.onRegionTapped = selectRegion
            scene.onDenTapped = returnToDen
            applySceneState()
        }
        .onChange(of: store.save) { _, _ in applySceneState() }
        .onChange(of: store.prefersReducedMotion) { _, _ in applySceneState() }
        .sheet(item: $selectedRegion) { selection in
            RegionInformationSheet(
                regionID: selection.id,
                onOpenRoute: {
                    selectedRegion = nil
                    showWinterwildsRoute = true
                },
                onReturnToDen: {
                    selectedRegion = nil
                    returnToDen()
                }
            )
            .presentationDetents([.height(300), .medium])
            .presentationDragIndicator(.visible)
            .presentationBackground(.thinMaterial)
        }
    }

    private var worldHeader: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("The First Land")
                    .font(.headline)
                Text(activeWorldStatus)
                    .font(.caption)
                    .foregroundStyle(TrailkinPalette.cream.opacity(0.72))
                    .lineLimit(2)
            }
            Spacer()
            regionMenu
        }
        .foregroundStyle(TrailkinPalette.cream)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(TrailkinPalette.bark.opacity(0.62), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(TrailkinPalette.gold.opacity(0.34), lineWidth: 1)
        )
    }

    private var regionMenu: some View {
        Menu {
            Button("Great Tree Den, return home", systemImage: "tree.fill", action: returnToDen)
            ForEach(GameContent.worldMapHitAreas.map(\.regionID), id: \.self) { regionID in
                let region = GameContent.region(regionID)
                let state = RegionProgressionService.state(for: region.id, in: store.save)
                let summary = [
                    region.name,
                    state.accessibleDescription,
                    accessibleProgress(for: regionID),
                    accessibleAction(for: regionID)
                ].compactMap { $0 }.joined(separator: ", ")
                Button(summary) {
                    selectRegion(region.id)
                }
            }
        } label: {
            Label("Regions", systemImage: "list.bullet.circle.fill")
                .labelStyle(.iconOnly)
                .font(.title2)
        }
        .accessibilityLabel("Accessible region selector")
        .accessibilityHint("Lists every visible region and its current state")
    }

    private var worldControls: some View {
        HStack(spacing: 10) {
            Spacer()
            compactMapButton("Recenter on home", systemImage: "tree.fill") {
                scene.recenterOnDen(animated: true)
            }
            compactMapButton("Recenter on current expedition", systemImage: "pawprint.fill") {
                scene.recenterOnExpedition(animated: true)
            }
        }
    }

    private func compactMapButton(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(TrailkinPalette.cream)
                .frame(width: 44, height: 44)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().stroke(TrailkinPalette.gold.opacity(0.52), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private var activeWorldStatus: String {
        if store.activeAdventure != nil {
            return "\(store.save.playerCompanion.customName) is exploring Winterwilds"
        }
        if RegionProgressionService.isComplete(.winterwilds, in: store.save) {
            return "Winterwilds complete · northern road revealed"
        }
        return "Choose a road from Hearthwood"
    }

    private func selectRegion(_ regionID: RegionID) {
        scene.recenter(on: regionID, animated: true)
        selectedRegion = RegionSelection(id: regionID)
    }

    private func accessibleAction(for regionID: RegionID) -> String {
        let state = RegionProgressionService.state(for: regionID, in: store.save)
        if regionID == .hearthwood { return "Return to the Great Tree Den" }
        if regionID == .winterwilds && state != .locked && state != .inaccessible && state != .future {
            return "Enter region"
        }
        return "Show journey information"
    }

    private func accessibleProgress(for regionID: RegionID) -> String? {
        let region = GameContent.region(regionID)
        let adventures = region.adventureIDs.map(GameContent.adventure)
        let required = adventures.reduce(0) { $0 + $1.requiredDistanceMeters }
        guard required > 0 else { return nil }
        let earned = adventures.reduce(0.0) { result, adventure in
            let progress = store.save.adventureProgress.first(where: { $0.adventureID == adventure.id })
            return result + min(progress?.accumulatedDistanceMeters ?? 0, adventure.requiredDistanceMeters)
        }
        return "\(Int(earned / required * 100)) percent complete"
    }

    private func applySceneState() {
        scene.apply(.make(from: store.save, reducedMotion: store.prefersReducedMotion))
    }

    private func returnToDen() {
        selectedRegion = nil
        showWinterwildsRoute = false
        onReturnToDen()
    }
}

private struct RegionSelection: Identifiable {
    let id: RegionID
}

private struct RegionInformationSheet: View {
    @Environment(AppStore.self) private var store
    let regionID: RegionID
    let onOpenRoute: () -> Void
    let onReturnToDen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .firstTextBaseline) {
                Text(region.name)
                    .font(.title2.bold())
                Spacer()
                Label(state.accessibleDescription, systemImage: stateIcon)
                    .font(.caption.bold())
                    .foregroundStyle(state == .locked || state == .inaccessible ? .secondary : TrailkinPalette.gold)
            }

            Text(region.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)

            if !region.adventureIDs.isEmpty {
                HStack {
                    Text("Regional completion")
                    Spacer()
                    Text("\(Int(regionalProgress * 100))%")
                        .monospacedDigit()
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                ProgressView(value: regionalProgress)
                    .tint(TrailkinPalette.gold)
                    .accessibilityLabel("Regional completion")
                    .accessibilityValue("\(Int(regionalProgress * 100)) percent")
            }

            if let explanation = lockedExplanation {
                Label(explanation, systemImage: "signpost.right.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }

            Spacer(minLength: 0)

            if primaryDestination == .greatTreeDen {
                actionButton("Return to the Great Tree Den", systemImage: "tree.fill", action: onReturnToDen)
            } else if case .regionalMap = primaryDestination {
                actionButton("Enter Region", systemImage: "map.fill", action: onOpenRoute)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 18)
        .accessibilityElement(children: .contain)
    }

    private var region: RegionDefinition { GameContent.region(regionID) }
    private var state: RegionMapState { RegionProgressionService.state(for: regionID, in: store.save) }
    private var primaryDestination: RegionSelectionDestination {
        WorldMapNavigationPolicy.primaryDestination(for: region, state: state)
    }

    private var regionalProgress: Double {
        let adventures = region.adventureIDs.map(GameContent.adventure)
        let required = adventures.reduce(0) { $0 + $1.requiredDistanceMeters }
        guard required > 0 else { return 0 }
        let earned = adventures.reduce(0.0) { result, adventure in
            let progress = store.save.adventureProgress.first(where: { $0.adventureID == adventure.id })
            return result + min(progress?.accumulatedDistanceMeters ?? 0, adventure.requiredDistanceMeters)
        }
        return earned / required
    }

    private func actionButton(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(title, systemImage: systemImage, action: action)
            .buttonStyle(.borderedProminent)
            .tint(TrailkinPalette.moss)
            .frame(maxWidth: .infinity)
    }

    private var stateIcon: String {
        switch state {
        case .unlocked: "flag.fill"
        case .active: "pawprint.fill"
        case .completed: "checkmark.seal.fill"
        case .locked: "lock.fill"
        case .inaccessible: "mountain.2.fill"
        case .future: "sparkles"
        }
    }

    private var lockedExplanation: String? {
        switch regionID {
        case .greenwayCrossing:
            "The southern gate is being prepared for a shorter future campaign with several branching roads."
        case .ambercoast:
            "The coastal paths are not open yet. Future roads may reach Ambercoast from more than one region."
        case .northernPass:
            RegionProgressionService.isComplete(.winterwilds, in: store.save)
                ? "Frostpeak has revealed this road, but the northern territory belongs to a future journey."
                : "Complete all three Winterwilds adventures to reveal the road through the mountains."
        case .westernHarbor, .mistboundIsles:
            "The harbor and fog-covered sea route hint at later island journeys. Sailing is not available yet."
        case .riverlands, .sunwardGrove:
            "A future branch from Greenway Crossing will lead toward this distant territory."
        case .hearthwood, .winterwilds:
            nil
        }
    }
}

private struct WinterwildsRouteMapView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var scene = RegionalRouteScene()
    @State private var selectedAdventure: AdventureSelection?
    @State private var completionPresentation: AdventureCompletionPresentation?

    var body: some View {
        ZStack {
            SpriteView(scene: scene, options: [.allowsTransparency])
                .ignoresSafeArea(edges: .horizontal)
                .accessibilityLabel("Winterwilds regional route map")
                .accessibilityHint("A continuous snowy trail curves east, northeast, and north toward Frostpeak")

            VStack(spacing: 10) {
                routeHeader
                Spacer()
                routeControls
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Color(red: 0.07, green: 0.12, blue: 0.16))
        .trailkinMapNavigationHidden()
        .onAppear {
            scene.scaleMode = .resizeFill
            scene.onAdventureTapped = { selectedAdventure = AdventureSelection(id: $0) }
            applySceneState()
        }
        .onChange(of: store.save.adventureProgress) { oldValue, newValue in
            presentNewCompletion(from: oldValue, to: newValue)
            applySceneState()
        }
        .onChange(of: store.save.playerCompanion.customName) { _, _ in applySceneState() }
        .onChange(of: store.prefersReducedMotion) { _, _ in applySceneState() }
        .sheet(item: $selectedAdventure) { selection in
            AdventureDetailSheet(adventureID: selection.id)
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $completionPresentation) { presentation in
            AdventureCompletionSheet(adventureID: presentation.id)
                .presentationDetents([.medium])
        }
    }

    private var routeHeader: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Winterwilds")
                    .font(.headline)
                Text(routeStatus)
                    .font(.caption)
                    .foregroundStyle(TrailkinPalette.cream.opacity(0.72))
            }
            Spacer()
            adventureMenu
        }
        .foregroundStyle(TrailkinPalette.cream)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(TrailkinPalette.bark.opacity(0.62), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(TrailkinPalette.gold.opacity(0.34), lineWidth: 1)
        )
    }

    private var adventureMenu: some View {
        Menu {
            ForEach(GameContent.adventures) { adventure in
                let state = RouteProgressService.nodeState(for: adventure.id, in: store.save)
                Button("\(adventure.name), \(state.accessibleDescription)") {
                    selectedAdventure = AdventureSelection(id: adventure.id)
                }
            }
        } label: {
            Label("Adventure nodes", systemImage: "list.bullet.circle.fill")
                .labelStyle(.iconOnly)
                .font(.title2)
        }
        .accessibilityLabel("Accessible adventure selector")
        .accessibilityHint("Lists every Winterwilds adventure and its state")
    }

    private var routeControls: some View {
        HStack(spacing: 10) {
            Spacer()
            routeButton("World", systemImage: "map.fill") { dismiss() }
            routeButton("Find Sipo", systemImage: "pawprint.fill") {
                scene.recenterOnExpedition(animated: true)
            }
        }
    }

    private func routeButton(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(TrailkinPalette.cream)
                .frame(width: 44, height: 44)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().stroke(TrailkinPalette.gold.opacity(0.52), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private var routeStatus: String {
        if let adventure = store.activeAdventure, let progress = store.activeAdventureProgress {
            let percent = Int(RouteProgressService.progressFraction(for: progress, definition: adventure) * 100)
            return "\(adventure.name) · \(percent)% complete"
        }
        return RegionProgressionService.isComplete(.winterwilds, in: store.save)
            ? "Region complete · every trail remains replayable"
            : "Choose an available trail"
    }

    private func applySceneState() {
        scene.apply(.make(from: store.save, reducedMotion: store.prefersReducedMotion))
    }

    private func presentNewCompletion(from old: [AdventureProgress], to new: [AdventureProgress]) {
        for progress in new {
            let oldCount = old.first(where: { $0.adventureID == progress.adventureID })?.completionCount ?? 0
            if progress.completionCount > oldCount {
                let presentation = AdventureCompletionPresentation(id: progress.adventureID)
                if store.prefersReducedMotion {
                    completionPresentation = presentation
                } else {
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(650))
                        completionPresentation = presentation
                    }
                }
                return
            }
        }
    }
}

private struct AdventureSelection: Identifiable {
    let id: AdventureID
}

private struct AdventureCompletionPresentation: Identifiable {
    let id: AdventureID
}

private struct AdventureDetailSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let adventureID: AdventureID

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Label(nodeState.accessibleDescription, systemImage: statusIcon)
                        .font(.headline)
                        .foregroundStyle(nodeState == .locked ? .secondary : TrailkinPalette.gold)
                    Text(adventure.description)
                    ProgressView(value: visibleDistance, total: adventure.requiredDistanceMeters)
                        .tint(TrailkinPalette.moss)
                    HStack {
                        Text("\(visibleDistance / 1_000, specifier: "%.1f") / \(adventure.requiredDistanceMeters / 1_000, specifier: "%.0f") km")
                        Spacer()
                        Text("\(Int(progressFraction * 100))%")
                    }
                    .font(.caption.monospacedDigit())

                    Label("Reward: \(GameContent.item(adventure.completionReward).name)", systemImage: progress.firstCompletionRewardClaimed ? "checkmark.seal.fill" : "scroll.fill")
                        .font(.subheadline)

                    discoverySection(title: "Common discoveries", rarity: .common)
                    discoverySection(title: "Uncommon discoveries", rarity: .uncommon)
                    rareDiscoverySection

                    if !progress.unlocked {
                        Label(lockedExplanation, systemImage: "lock.fill")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else if progress.active {
                        Button("Resume Expedition", systemImage: "pawprint.fill") { dismiss() }
                            .buttonStyle(.borderedProminent)
                            .tint(TrailkinPalette.moss)
                    } else if progress.completionCount > 0 {
                        Button("Replay Adventure", systemImage: "arrow.clockwise") {
                            store.activateAdventure(adventureID)
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(TrailkinPalette.moss)
                    } else {
                        Button("Select Adventure", systemImage: "flag.fill") {
                            store.activateAdventure(adventureID)
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(TrailkinPalette.moss)
                    }
                }
                .padding()
            }
            .navigationTitle(adventure.name)
            .trailkinInlineNavigationTitle()
        }
    }

    private var adventure: AdventureDefinition { GameContent.adventure(adventureID) }
    private var progress: AdventureProgress {
        store.save.adventureProgress.first(where: { $0.adventureID == adventureID })
            ?? AdventureProgress(adventureID: adventureID)
    }
    private var nodeState: RouteNodeState { RouteProgressService.nodeState(for: adventureID, in: store.save) }
    private var visibleDistance: Double { min(progress.accumulatedDistanceMeters, adventure.requiredDistanceMeters) }
    private var progressFraction: Double { RouteProgressService.progressFraction(for: progress, definition: adventure) }

    private var statusIcon: String {
        switch nodeState {
        case .locked: "lock.fill"
        case .available: "flag.fill"
        case .active: "pawprint.fill"
        case .complete: "checkmark.seal.fill"
        case .replayable: "arrow.clockwise.circle.fill"
        }
    }

    private var lockedExplanation: String {
        guard let index = GameContent.winterwilds.adventureIDs.firstIndex(of: adventureID), index > 0 else {
            return "This trail is not available yet."
        }
        return "Complete \(GameContent.adventure(GameContent.winterwilds.adventureIDs[index - 1]).name) to unlock this trail."
    }

    private func discoverySection(title: String, rarity: ItemRarity) -> some View {
        let items = adventure.possibleDiscoveries.map(GameContent.item).filter { $0.rarity == rarity }
        return VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.caption.bold())
            Text(items.isEmpty ? "None on this trail" : items.map(\.name).joined(separator: ", "))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var rareDiscoverySection: some View {
        let items = adventure.possibleDiscoveries.map(GameContent.item).filter { $0.rarity == .rare }
        return VStack(alignment: .leading, spacing: 5) {
            Text("Rare discoveries").font(.caption.bold())
            if items.isEmpty {
                Text("No rare discovery recorded")
            } else {
                ForEach(items) { item in
                    let discovered = store.save.inventoryQuantity(item.id) > 0
                    Label(discovered ? item.name : "Undiscovered silhouette", systemImage: discovered ? "sparkles" : "questionmark.diamond.fill")
                }
            }
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
    }
}

private struct AdventureCompletionSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let adventureID: AdventureID

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: RegionProgressionService.isComplete(.winterwilds, in: store.save) ? "snowflake.circle.fill" : "checkmark.seal.fill")
                .font(.system(size: 52))
                .foregroundStyle(TrailkinPalette.gold)
            Text("\(GameContent.adventure(adventureID).name) Complete")
                .font(.title2.bold())
            Text("Blueprint earned: \(GameContent.item(GameContent.adventure(adventureID).completionReward).name)")
                .multilineTextAlignment(.center)
            if RegionProgressionService.isComplete(.winterwilds, in: store.save) {
                Text("Winterwilds is complete. Winter Haven is open, and a future northern road now shines beyond Frostpeak.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                Text("The next trail has opened. Any overflow distance has already carried forward safely.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            Button("Continue", action: { dismiss() })
                .buttonStyle(.borderedProminent)
                .tint(TrailkinPalette.moss)
        }
        .padding(24)
    }
}

struct AdventureScreen_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            AdventureScreen().environment(PreviewSupport.store(onboarded: true)).frame(width: 320, height: 568).previewDisplayName("Compact iPhone")
            AdventureScreen().environment(PreviewSupport.store(onboarded: true)).frame(width: 390, height: 844).previewDisplayName("Standard iPhone")
            AdventureScreen().environment(PreviewSupport.store(onboarded: true)).frame(width: 430, height: 932).previewDisplayName("Large Pro Max")
        }
    }
}

private extension View {
    @ViewBuilder
    func trailkinMapNavigationHidden() -> some View {
        #if os(iOS)
        toolbar(.hidden, for: .navigationBar)
        #else
        self
        #endif
    }

    @ViewBuilder
    func trailkinInlineNavigationTitle() -> some View {
        #if os(iOS)
        navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }
}
