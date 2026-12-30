import SwiftUI

struct DurationPicker: View {
    @Binding var duration: Int
    let showHours: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 0))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 0))
        layout {
            if showHours {
                wheel("Hours", unit: 3_600, count: 24)
            }
            wheel("Minutes", unit: 60, count: 60)
            wheel("Seconds", unit: 1, count: 60)
        }
    }

    private func wheel(_ title: LocalizedStringKey, unit: Int, count: Int) -> some View {
        let selection = Binding(
            get: { duration / unit % count },
            set: { value in
                let previous = duration / unit % count
                duration += (value - previous) * unit
            }
        )
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: 8))
            : AnyLayout(VStackLayout(spacing: 0))
        return layout {
            Text(title)
                .font(.fredokaSecondary(size: 15, relativeTo: .subheadline))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: dynamicTypeSize.isAccessibilitySize ? .leading : .center)
            Picker(title, selection: selection) {
                ForEach(0..<count, id: \.self) { value in
                    Text(value.formatted())
                        .font(.fredokaPrimary(size: 22))
                        .tag(value)
                }
            }
            .pickerStyle(.wheel)
            // Native wheel rows stay fixed in height even at accessibility sizes.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .labelsHidden()
            .accessibilityLabel(Text(title))
            .frame(minWidth: 0, maxWidth: dynamicTypeSize.isAccessibilitySize ? 96 : .infinity)
            .frame(height: 108)
            .clipped()
        }
    }
}
