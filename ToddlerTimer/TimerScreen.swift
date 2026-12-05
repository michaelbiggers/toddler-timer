import SwiftUI

struct TimerScreen: View {
    @Environment(ArtworkSubscription.self) private var subscription
    @State private var artwork = ArtworkSelection(preferences: TimerPreferences.defaults)
    @State private var showingCustomization = false

    var body: some View {
        let image = artwork.selected(for: .image, access: subscription.access)
        let background = artwork.selected(for: .background, access: subscription.access)
        TimerLayout {
            Image(image.asset, label: Text(image.name))
                .resizable()
                .scaledToFill()
        } panel: {
            VStack(spacing: 12) {
                ReadyPanel()

                ArtworkSetupActions(
                    customize: { showingCustomization = true },
                    shuffle: { artwork.shuffle(access: subscription.access) }
                )
            }
        }
        .background {
            TimerBackdrop(asset: background.asset, label: background.name)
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
