import Foundation
import Observation

@MainActor
@Observable
final class AppStore {
    private let repository: any GameSaveRepositoryProtocol
    private let debugDistanceProvider: DebugWalkingDistanceProvider

    private(set) var save: GameSaveSnapshot
    var selectedDenObjectID: DenObjectID?
    var latestMessage: String?
    var celebrationToken = 0
    var companionDialogue: String?
    var prefersReducedMotion = false

    init(repository: any GameSaveRepositoryProtocol, debugDistanceProvider: DebugWalkingDistanceProvider = .init()) {
        self.repository = repository
        self.debugDistanceProvider = debugDistanceProvider
        self.save = repository.loadOrCreate()
    }

    var activeAdventure: AdventureDefinition? {
        save.activeAdventureID.map(GameContent.adventure)
    }

    var activeAdventureProgress: AdventureProgress? {
        guard let id = save.activeAdventureID else { return nil }
        return save.adventureProgress.first(where: { $0.adventureID == id })
    }

    var currentDayPhase: DayPhase {
        save.dayPhaseOverride ?? DayPhaseCalculator.phase(for: Date())
    }

    var builtObjectIDs: Set<DenObjectID> {
        Set(save.denObjects.filter(\.built).map(\.objectID))
    }

    var selectedDenObject: DenObjectDefinition? {
        selectedDenObjectID.map(GameContent.denObject)
    }

    func completeOnboarding(companionName: String) {
        let trimmed = companionName.trimmingCharacters(in: .whitespacesAndNewlines)
        save.playerCompanion.customName = trimmed.isEmpty ? GameContent.sipo.name : String(trimmed.prefix(24))
        save.onboardingCompleted = true
        persist()
    }

    func renameCompanion(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        save.playerCompanion.customName = String(trimmed.prefix(24))
        persist()
    }

    func activateAdventure(_ id: AdventureID) {
        if AdventureProgressEngine.setActive(id, in: &save) {
            persist()
        }
    }

    func addDebugDistance(_ meters: Double) async {
        await debugDistanceProvider.enqueue(meters)
        await importWalkingDistance()
    }

    func addEnoughToCompleteCurrentAdventure() async {
        guard let definition = activeAdventure, let progress = activeAdventureProgress else { return }
        await addDebugDistance(max(0, definition.requiredDistanceMeters - progress.accumulatedDistanceMeters))
    }

    func importWalkingDistance() async {
        do {
            let distance = try await debugDistanceProvider.fetchNewDistanceMeters()
            guard distance > 0 else { return }
            let previousLevel = save.playerCompanion.visibleBondLevel
            let result = AdventureProgressEngine.advance(distanceMeters: distance, save: &save)
            if !result.completedAdventureIDs.isEmpty || save.playerCompanion.visibleBondLevel > previousLevel {
                celebrate()
            }
            latestMessage = result.completedAdventureIDs.last.map { "Completed \(GameContent.adventure($0).name)!" }
            persist()
        } catch {
            latestMessage = "Distance could not be imported."
        }
    }

    func collectNextLoot() {
        if LootCollectionService.collectNext(in: &save) != nil {
            if save.pendingLoot.isEmpty { celebrate() }
            persist()
        }
    }

    func collectAllLoot() {
        guard LootCollectionService.collectAll(in: &save) > 0 else { return }
        celebrate()
        persist()
    }

    func constructSelectedObject() {
        guard let objectID = selectedDenObjectID else { return }
        do {
            try DenConstructionService.construct(objectID, in: &save)
            latestMessage = "\(GameContent.denObject(objectID).name) is ready!"
            selectedDenObjectID = nil
            celebrate()
            persist()
        } catch {
            latestMessage = (error as? LocalizedError)?.errorDescription ?? "That cannot be built yet."
        }
    }

    func inspect(zone: DenZone) {
        let candidates = GameContent.denObjects.filter { $0.zone == zone }
        selectedDenObjectID = candidates.first(where: { candidate in
            save.denObjects.first(where: { $0.objectID == candidate.id })?.built == true
        })?.id ?? candidates.first?.id
    }

    func reactToCompanionTap() {
        let lines = [
            "I wonder what the pines are whispering.",
            "The trail smells like snow and wildflowers!",
            "Let's bring home something beautiful.",
            "This den is becoming our favorite place."
        ]
        let index = Int(save.deterministicRandomSeed % UInt64(lines.count))
        save.deterministicRandomSeed &+= 1
        companionDialogue = lines[index]
        celebrate()
        persist()
    }

    func setSeed(_ seed: UInt64) {
        save.deterministicRandomSeed = seed
        persist()
    }

    func setDayPhaseOverride(_ phase: DayPhase?) {
        save.dayPhaseOverride = phase
        persist()
    }

    func resetSave() {
        do {
            save = try repository.reset()
            selectedDenObjectID = nil
            latestMessage = "Local save reset."
        } catch {
            latestMessage = "The local save could not be reset."
        }
    }

    private func celebrate() { celebrationToken &+= 1 }

    private func persist() {
        do { try repository.save(save) }
        catch { latestMessage = "Progress is loaded, but could not be saved." }
    }
}
