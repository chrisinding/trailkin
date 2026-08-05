import SwiftUI

#if DEBUG
struct DebugPanel: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var seedText = ""
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Simulated Journey") {
                    distanceButton("Add 500 metres", meters: 500)
                    distanceButton("Add 1 kilometre", meters: 1_000)
                    distanceButton("Add 5 kilometres", meters: 5_000)
                    distanceButton("Add 25 kilometres", meters: 25_000)
                    Button("Complete Current Adventure") {
                        Task { await store.addEnoughToCompleteCurrentAdventure() }
                    }
                    .accessibilityHint("Sends the remaining distance through the normal adventure engine")
                }

                Section("Deterministic Loot Seed") {
                    TextField("Unsigned integer", text: $seedText)
                        .keyboardType(.numberPad)
                        .accessibilityLabel("Random seed")
                    Button("Apply Seed") {
                        if let seed = UInt64(seedText) { store.setSeed(seed) }
                    }
                    Button("Reset Seed to 24301") {
                        seedText = "24301"
                        store.setSeed(24_301)
                    }
                    Text("Current internal state: \(store.save.deterministicRandomSeed)")
                        .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }

                Section("Time of Day") {
                    Picker("Scene phase", selection: dayBinding) {
                        Text("Local Time").tag(Optional<DayPhase>.none)
                        ForEach(DayPhase.allCases, id: \.self) { phase in
                            Text(phase.rawValue.capitalized).tag(Optional(phase))
                        }
                    }
                }

                Section("Local Save") {
                    Button("Reset Local Save", role: .destructive) { confirmReset = true }
                }
            }
            .navigationTitle("Trail Workshop")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .onAppear { seedText = String(store.save.deterministicRandomSeed) }
            .alert("Reset all local progress?", isPresented: $confirmReset) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    store.resetSave()
                    dismiss()
                }
            } message: {
                Text("This removes onboarding, discoveries, Bond, adventures, and den construction from this device.")
            }
        }
    }

    private func distanceButton(_ label: String, meters: Double) -> some View {
        Button(label) { Task { await store.addDebugDistance(meters) } }
    }

    private var dayBinding: Binding<DayPhase?> {
        Binding(get: { store.save.dayPhaseOverride }, set: { store.setDayPhaseOverride($0) })
    }
}
#endif
