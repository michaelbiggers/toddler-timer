import SwiftUI

struct TimerPresets: RawRepresentable, Equatable {
    static let allowedSeconds = 1..<3600
    private(set) var seconds = [10, 60, 120, 300]

    init() {}

    init?(rawValue: String) {
        guard let values = try? JSONDecoder().decode([Int].self, from: Data(rawValue.utf8)),
              values.count == seconds.count,
              values.allSatisfy(Self.allowedSeconds.contains) else { return nil }
        seconds = values
    }

    var rawValue: String {
        "[" + seconds.map(String.init).joined(separator: ",") + "]"
    }

    mutating func replace(at index: Int, with value: Int) {
        guard seconds.indices.contains(index), Self.allowedSeconds.contains(value) else { return }
        seconds[index] = value
    }

    func title(at index: Int) -> String {
        let value = seconds[index]
        if value < 60 { return "\(value) sec" }
        if value.isMultiple(of: 60) { return "\(value / 60) min" }
        return Duration.seconds(value).formatted(.time(pattern: .minuteSecond))
    }

    func spokenTime(at index: Int) -> String {
        Duration.seconds(seconds[index]).formatted(.units(allowed: [.minutes, .seconds], width: .wide))
    }
}

struct PresetSettings: View {
    @AppStorage("timerPresets") private var presets = TimerPresets()
    private let defaults = TimerPresets()
    @State private var confirmingReset = false

    var body: some View {
        Form {
            ForEach(presets.seconds.indices, id: \.self) { index in
                let name = "Preset \(index + 1)"
                NavigationLink {
                    PresetEditor(name: name, duration: presets.seconds[index]) { value in
                        presets.replace(at: index, with: value)
                    }
                } label: {
                    LabeledContent(name, value: presets.title(at: index))
                }
                .accessibilityLabel(name)
                .accessibilityValue(presets.spokenTime(at: index))
            }

            Section {
                Button("Reset to Defaults", role: .destructive) {
                    confirmingReset = true
                }
                .disabled(presets == defaults)
                .alert("Reset Presets?", isPresented: $confirmingReset) {
                    Button("Reset", role: .destructive) { presets = defaults }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    let times = defaults.seconds.indices.map { defaults.title(at: $0) }
                    Text("This replaces all four presets with \(times.formatted(.list(type: .and))).")
                }
            }
        }
        .font(.fredokaRegular)
        .navigationTitle("Edit Presets")
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Edit Presets").font(.fredokaRegular)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct PresetEditor: View {
    let name: String
    @State var duration: Int
    let save: (Int) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            DurationPicker(duration: $duration, showHours: false)
                .padding()
        }
        .navigationTitle(name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(name).font(.fredokaRegular)
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
                    .font(.fredokaRegular)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    save(duration)
                    dismiss()
                }
                .font(.fredokaRegular)
                .disabled(!TimerPresets.allowedSeconds.contains(duration))
            }
        }
    }
}
