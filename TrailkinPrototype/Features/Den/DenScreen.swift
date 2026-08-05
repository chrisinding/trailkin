import SwiftUI
import SpriteKit

struct DenScreen: View {
    @Environment(AppStore.self) private var store
    @State private var scene = DenScene()
    @State private var showDebug = false

    var body: some View {
        ZStack {
            SpriteView(scene: scene, options: [.allowsTransparency])
                .ignoresSafeArea(edges: .horizontal)
                .accessibilityLabel("Great Tree Den game world")
            VStack(spacing: 10) {
                denHUD
                Spacer()
                if let dialogue = store.companionDialogue {
                    Text(dialogue)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(TrailkinPalette.bark)
                        .padding(10)
                        .background(TrailkinPalette.cream)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .transition(.scale)
                        .onTapGesture { store.companionDialogue = nil }
                        .accessibilityHint("Tap to dismiss")
                }
                #if DEBUG
                Button {
                    showDebug.toggle()
                } label: {
                    Label("Trail Workshop", systemImage: "hammer.fill")
                }
                .buttonStyle(.borderedProminent)
                .tint(TrailkinPalette.bark.opacity(0.9))
                .accessibilityHint("Opens simulated distance and time controls")
                #endif
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 6)
        }
        .onAppear {
            scene.scaleMode = .resizeFill
            scene.onZoneTapped = { zone in store.inspect(zone: zone) }
            scene.onCompanionTapped = { store.reactToCompanionTap() }
            applySceneState()
        }
        .onChange(of: store.builtObjectIDs) { _, _ in applySceneState() }
        .onChange(of: store.currentDayPhase) { _, _ in applySceneState() }
        .onChange(of: store.celebrationToken) { _, _ in applySceneState() }
        .task {
            while !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(60)) }
                catch { break }
                applySceneState()
            }
        }
        .sheet(isPresented: Binding(
            get: { store.selectedDenObjectID != nil },
            set: { if !$0 { store.selectedDenObjectID = nil } }
        )) {
            ConstructionSheet()
                .presentationDetents([.medium, .large])
        }
        #if DEBUG
        .sheet(isPresented: $showDebug) { DebugPanel() }
        #endif
        .alert("Trail Note", isPresented: Binding(
            get: { store.latestMessage != nil },
            set: { if !$0 { store.latestMessage = nil } }
        )) {
            Button("OK") { store.latestMessage = nil }
        } message: {
            Text(store.latestMessage ?? "")
        }
    }

    private var denHUD: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.save.playerCompanion.customName).font(.headline)
                Text("Bond \(store.save.playerCompanion.visibleBondLevel) — \(store.save.playerCompanion.currentBondTitle)")
                    .font(.caption)
            }
            Spacer()
            if let adventure = store.activeAdventure, let progress = store.activeAdventureProgress {
                VStack(alignment: .trailing, spacing: 4) {
                    Text(adventure.name).font(.caption.bold())
                    ProgressView(value: progress.accumulatedDistanceMeters, total: adventure.requiredDistanceMeters)
                        .frame(width: 100)
                    Text("\(progress.accumulatedDistanceMeters / 1000, specifier: "%.1f") / \(adventure.requiredDistanceMeters / 1000, specifier: "%.0f") km")
                        .font(.caption2.monospacedDigit())
                }
                .accessibilityElement(children: .combine)
            } else {
                Text("All known trails explored").font(.caption)
            }
        }
        .foregroundStyle(TrailkinPalette.cream)
        .pixelPanel()
    }

    private func applySceneState() {
        scene.apply(
            DenSceneRenderState(
                builtObjectIDs: store.builtObjectIDs,
                dayPhase: store.currentDayPhase,
                companionName: store.save.playerCompanion.customName,
                celebrationToken: store.celebrationToken,
                reducedMotion: store.prefersReducedMotion,
                winterHavenUnlocked: store.save.unlockedHomeAreas.contains(.winterHaven)
            )
        )
    }
}

enum PreviewSupport {
    @MainActor static func store(onboarded: Bool = false) -> AppStore {
        let store = AppStore(repository: InMemoryGameSaveRepository())
        if onboarded { store.completeOnboarding(companionName: "Sipo") }
        return store
    }
}

struct DenScreen_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            DenScreen().environment(PreviewSupport.store(onboarded: true)).frame(width: 320, height: 568).previewDisplayName("Compact iPhone")
            DenScreen().environment(PreviewSupport.store(onboarded: true)).frame(width: 390, height: 844).previewDisplayName("Standard iPhone")
            DenScreen().environment(PreviewSupport.store(onboarded: true)).frame(width: 430, height: 932).previewDisplayName("Large Pro Max")
        }
    }
}
