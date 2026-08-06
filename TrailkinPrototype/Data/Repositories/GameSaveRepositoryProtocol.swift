import Foundation

@MainActor
protocol GameSaveRepositoryProtocol: AnyObject {
    func loadOrCreate() -> GameSaveSnapshot
    func save(_ snapshot: GameSaveSnapshot) throws
    func reset() throws -> GameSaveSnapshot
}

@MainActor
final class InMemoryGameSaveRepository: GameSaveRepositoryProtocol {
    private var snapshot: GameSaveSnapshot

    init(snapshot: GameSaveSnapshot = .fresh()) {
        self.snapshot = GameSaveMigration.reconciled(snapshot)
    }

    func loadOrCreate() -> GameSaveSnapshot { snapshot }

    func save(_ snapshot: GameSaveSnapshot) throws {
        self.snapshot = snapshot
    }

    func reset() throws -> GameSaveSnapshot {
        snapshot = .fresh()
        return snapshot
    }
}
