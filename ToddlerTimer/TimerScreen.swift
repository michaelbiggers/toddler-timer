import SwiftUI

struct TimerScreen: View {
    @State private var artwork = ArtworkSelection(preferences: TimerPreferences.defaults)
    @State private var showingCustomization = false

    var body: some View {
        TimerLayout {
            Image(artwork.image.asset, label: Text(artwork.image.name))
                .resizable()
                .scaledToFill()
        } panel: {
            VStack(spacing: 12) {
                ReadyPanel()

                ArtworkSetupActions(
                    customize: { showingCustomization = true },
                    shuffle: artwork.shuffle
                )
            }
        }
        .background {
            TimerBackdrop(asset: artwork.background.asset, label: artwork.background.name)
        }
        .tint(Color.accentColor)
        .sheet(isPresented: $showingCustomization) {
            ArtworkCustomization(selection: artwork)
        }
    }
}

struct ReadyPanel: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("Ready")
                .font(.title2.weight(.semibold))
                .accessibilityAddTraits(.isHeader)

            Text("2:00")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .monospacedDigit()

            Text("🎀")
                .font(.title)
                .accessibilityLabel("Bow")
        }
    }
}
