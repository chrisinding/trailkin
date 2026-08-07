import SwiftUI

struct RootView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if store.save.onboardingCompleted {
                MainGameView()
            } else {
                OnboardingView()
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { store.prefersReducedMotion = reduceMotion }
        .onChange(of: reduceMotion) { _, value in store.prefersReducedMotion = value }
    }
}

private struct MainGameView: View {
    @Environment(AppStore.self) private var store
    @State private var selection: Int

    init() {
        let opensWorldMap = ProcessInfo.processInfo.arguments.contains("-OpenWorldMap")
        _selection = State(initialValue: opensWorldMap ? 1 : 0)
    }

    var body: some View {
        #if os(iOS)
        gameTabs
            .fullScreenCover(isPresented: pendingLootBinding) { LootRevealView() }
        #else
        gameTabs
            .sheet(isPresented: pendingLootBinding) { LootRevealView() }
        #endif
    }

    private var gameTabs: some View {
        TabView(selection: $selection) {
            DenScreen()
                .tabItem { Label("Den", systemImage: "tree.fill") }
                .tag(0)
            AdventureScreen(onReturnToDen: { selection = 0 })
                .tabItem { Label("Adventure", systemImage: "map.fill") }
                .tag(1)
            InventoryScreen()
                .tabItem { Label("Inventory", systemImage: "backpack.fill") }
                .tag(2)
            CompanionScreen()
                .tabItem { Label("Companion", systemImage: "pawprint.fill") }
                .tag(3)
        }
        .tint(TrailkinPalette.gold)
    }

    private var pendingLootBinding: Binding<Bool> {
        Binding(
            get: { !store.save.pendingLoot.isEmpty },
            set: { presented in if !presented { store.collectAllLoot() } }
        )
    }
}

enum TrailkinPalette {
    static let bark = Color(red: 0.19, green: 0.11, blue: 0.08)
    static let moss = Color(red: 0.25, green: 0.38, blue: 0.22)
    static let cream = Color(red: 0.95, green: 0.88, blue: 0.68)
    static let gold = Color(red: 0.93, green: 0.66, blue: 0.26)
    static let snow = Color(red: 0.75, green: 0.87, blue: 0.91)
}

struct PixelPanelModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(TrailkinPalette.bark.opacity(0.9))
            .overlay(Rectangle().stroke(TrailkinPalette.gold.opacity(0.65), lineWidth: 2))
    }
}

extension View {
    func pixelPanel() -> some View { modifier(PixelPanelModifier()) }
}
