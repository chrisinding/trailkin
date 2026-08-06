import Foundation
import SwiftData

@Model
final class GameSaveRecord {
    @Attribute(.unique) var slotID: String
    var saveVersion: Int
    var payload: Data

    init(slotID: String = "local-player", saveVersion: Int, payload: Data) {
        self.slotID = slotID
        self.saveVersion = saveVersion
        self.payload = payload
    }
}

@MainActor
final class SwiftDataGameSaveRepository: GameSaveRepositoryProtocol {
    private let context: ModelContext
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(context: ModelContext) {
        self.context = context
        encoder.outputFormatting = [.sortedKeys]
    }

    func loadOrCreate() -> GameSaveSnapshot {
        do {
            var descriptor = FetchDescriptor<GameSaveRecord>()
            descriptor.fetchLimit = 1
            if let record = try context.fetch(descriptor).first,
               let decoded = try? decoder.decode(GameSaveSnapshot.self, from: record.payload),
               decoded.saveVersion <= GameSaveSnapshot.currentVersion {
                return migrate(decoded)
            }
            return try reset()
        } catch {
            return GameSaveSnapshot.fresh()
        }
    }

    func save(_ snapshot: GameSaveSnapshot) throws {
        let data = try encoder.encode(snapshot)
        var descriptor = FetchDescriptor<GameSaveRecord>()
        descriptor.fetchLimit = 1
        if let record = try context.fetch(descriptor).first {
            record.saveVersion = snapshot.saveVersion
            record.payload = data
        } else {
            context.insert(GameSaveRecord(saveVersion: snapshot.saveVersion, payload: data))
        }
        try context.save()
    }

    func reset() throws -> GameSaveSnapshot {
        let records = try context.fetch(FetchDescriptor<GameSaveRecord>())
        for record in records { context.delete(record) }
        let fresh = GameSaveSnapshot.fresh()
        try save(fresh)
        return fresh
    }

    private func migrate(_ snapshot: GameSaveSnapshot) -> GameSaveSnapshot {
        // Map state is derived from the existing adventure chain. Version 1 remains
        // readable; this reconciliation only supplies new derived defaults.
        GameSaveMigration.reconciled(snapshot)
    }

    static func inMemory() throws -> (ModelContainer, SwiftDataGameSaveRepository) {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: GameSaveRecord.self, configurations: configuration)
        return (container, SwiftDataGameSaveRepository(context: ModelContext(container)))
    }
}
