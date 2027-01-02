import SwiftUI

enum FinalePlacement: String {
    case inFront
    case behind
}

struct TimerSettings: View {
    @AppStorage("showHours") private var showHours = false
    @AppStorage("showPresets") private var showPresets = true
    @AppStorage("playFinaleOnStop") private var playFinaleOnStop = false
    @AppStorage("finalePlacement") private var finalePlacement = FinalePlacement.inFront
    @AppStorage("reduceCelebrationMotion") private var reduceFinaleMotion = false
    @AppStorage("includeCustomImagesInShuffle") private var includeCustomImagesInShuffle = false
    @Environment(ArtworkStore.self) private var artworkStore
    @State private var restoreResult: RestoreResult?
    @State private var isWorking = false
    @Environment(\.dismiss) private var dismiss

    @Binding private var checkWhenOpeningSettings: Bool
    @State private var gate = ParentalGate()
    @State private var checkedOnEntry: Bool

    init(checkWhenOpeningSettings: Binding<Bool>) {
        _checkWhenOpeningSettings = checkWhenOpeningSettings
        _checkedOnEntry = State(initialValue: checkWhenOpeningSettings.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Timer Behavior") {
                    behaviorToggle("Show Hours", isOn: $showHours, help: "Set timers for 1 hour or more.")
                    behaviorToggle("Show Presets", isOn: $showPresets, help: "Show quick-set times above the timer.")
                    if showPresets {
                        NavigationLink("Edit Presets") { PresetSettings() }
                    }
                    behaviorToggle("Play Finale on Stop", isOn: $playFinaleOnStop, help: "Show the finale when you stop early.")
                    Picker("Finale Placement", selection: $finalePlacement) {
                        Text("In Front").tag(FinalePlacement.inFront)
                        Text("Behind").tag(FinalePlacement.behind)
                    }
                    .pickerStyle(.menu)
                    Toggle("Reduce Finale Motion", isOn: $reduceFinaleMotion)
                    Toggle("Include custom images in Shuffle", isOn: $includeCustomImagesInShuffle)
                }
                Section("Collections") {
                    ForEach(artworkStore.access.collectionNames, id: \.self) { name in
                        Text(name)
                    }
                    Button("Restore purchases") {
                        isWorking = true
                        Task {
                            restoreResult = await artworkStore.restorePurchases()
                            isWorking = false
                        }
                    }
                    .disabled(isWorking)
                }

                Section("Parental gate") {
                    GateMethodPicker(editGate: editGate)
                    Toggle("Check when opening Settings", isOn: Binding(
                        get: { checkWhenOpeningSettings },
                        set: { enabled in
                            editGate { checkWhenOpeningSettings = enabled }
                        }
                    ))
                }

                Section("About") {
                    Link(destination: URL(string: "https://michaelbiggers.com/two-more-minutes/privacy")!) {
                        Label("Privacy Policy", systemImage: "arrow.up.right.square")
                    }
                }
            }
            .font(.fredokaRegular)
            .parentalGate(gate)
            .alert("Collections", isPresented: Binding(
                get: { restoreResult != nil },
                set: { if !$0 { restoreResult = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(restoreResult?.message ?? "")
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings").font(.fredokaRegular)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { dismiss() }
                        .font(.fredokaRegular)
                }
            }
        }
    }

    private func editGate(_ action: @escaping () -> Void) {
        gate.request(requiresCheck: !checkedOnEntry, action: action)
    }

    private func behaviorToggle(_ title: LocalizedStringKey, isOn: Binding<Bool>, help: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(title, isOn: isOn)
            Text(help)
                .font(.fredokaRegular(size: 13, relativeTo: .footnote))
                .foregroundStyle(.secondary)
        }
    }
}
