import SwiftUI

struct DurationPicker: View {
    @Binding var duration: Int

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width / 3
            HStack(alignment: .top, spacing: 0) {
                wheel("Hours", unit: 3_600, count: 24, width: width)
                wheel("Minutes", unit: 60, count: 60, width: width)
                wheel("Seconds", unit: 1, count: 60, width: width)
            }
        }
        .frame(height: 132)
    }

    private func wheel(_ title: LocalizedStringKey, unit: Int, count: Int, width: CGFloat) -> some View {
        let selection = Binding(
            get: { duration / unit % count },
            set: { value in
                let previous = duration / unit % count
                duration += (value - previous) * unit
            }
        )
        return VStack(spacing: 0) {
            Text(title)
                .font(.subheadline)
            Picker(title, selection: selection) {
                ForEach(0..<count, id: \.self) { value in
                    Text(value.formatted()).tag(value)
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .accessibilityLabel(Text(title))
            .frame(width: width, height: 108)
            .clipped()
        }
        .frame(width: width)
    }
}
