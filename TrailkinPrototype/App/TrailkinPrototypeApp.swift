import SwiftUI
import SwiftData

@main
struct TrailkinPrototypeApp: App {
    private let modelContainer: ModelContainer
    private let store: AppStore

    init() {
        let container: ModelContainer
        do {
            container = try ModelContainer(for: GameSaveRecord.self)
        } catch {
            let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
            do {
                container = try ModelContainer(for: GameSaveRecord.self, configurations: configuration)
            } catch {
                fatalError("Unable to create a local or in-memory game container: \(error.localizedDescription)")
            }
        }
        modelContainer = container
        store = AppStore(repository: SwiftDataGameSaveRepository(context: ModelContext(container)))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
        }
        .modelContainer(modelContainer)
    }
}
