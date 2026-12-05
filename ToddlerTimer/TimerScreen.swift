import SwiftUI

struct TimerScreen: View {
    var body: some View {
        TimerLayout {
            Image("Puppy", label: Text("Puppy"))
                .resizable()
                .scaledToFill()
        } panel: {
            ReadyPanel()
        }
        .background {
            TimerBackdrop(asset: "Orchard", label: "Orchard")
        }
        .tint(Color.accentColor)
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
