#if DEBUG
import SwiftUI

// Throwaway Xcode preview for choosing a vivid treatment for the bundled art.
private struct ArtworkFilterPrototype: View {
    @State private var portrait = "Fox"
    @State private var background = "Meadow"
    @State private var portraitHue = 0.0
    @State private var backgroundHue = 0.0
    @State private var saturation = 1.4
    @State private var contrast = 1.05

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    artworkPicker(.image, selection: $portrait)
                    Spacer()
                    artworkPicker(.background, selection: $background)
                }
                ForEach([false, true], id: \.self) { vivid in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(vivid ? "Vivid" : "Subtle · original").font(.headline)
                        GeometryReader { geometry in
                            ZStack {
                                Image(decorative: background)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: geometry.size.width, height: geometry.size.height)
                                    .clipped()
                                    .hueRotation(.degrees(vivid ? backgroundHue : 0))
                                Image(decorative: portrait)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 110, height: 110)
                                    .clipShape(Circle())
                                    .hueRotation(.degrees(vivid ? portraitHue : 0))
                            }
                            .saturation(vivid ? saturation : 1)
                            .contrast(vivid ? contrast : 1)
                        }
                        .frame(height: 155)
                    }
                }
                hueSlider("Portrait hue", angle: $portraitHue)
                hueSlider("Background hue", angle: $backgroundHue)
                Text("Saturation \(saturation, specifier: "%.2f")×")
                Slider(value: $saturation, in: 1...2, step: 0.05)
                    .accessibilityLabel("Saturation")
                Text("Contrast \(contrast, specifier: "%.2f")×")
                Slider(value: $contrast, in: 1...1.2, step: 0.01)
                    .accessibilityLabel("Contrast")
            }
            .padding()
        }
    }

    private func hueSlider(_ title: String, angle: Binding<Double>) -> some View {
        VStack(alignment: .leading) {
            Text("\(title) \(Int(angle.wrappedValue))°")
            Slider(value: angle, in: -180...180, step: 1)
                .accessibilityLabel(title)
        }
    }

    private func artworkPicker(_ kind: Artwork.Kind, selection: Binding<String>) -> some View {
        Picker(kind.rawValue, selection: selection) {
            ForEach(ArtworkCatalog.choices(for: kind)) { artwork in
                Text(artwork.name).tag(artwork.asset)
            }
        }
        .pickerStyle(.menu)
    }
}

#Preview("Vivid artwork comparison") {
    ArtworkFilterPrototype()
}
#endif
