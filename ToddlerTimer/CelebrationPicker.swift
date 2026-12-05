import SwiftUI

enum Celebration: String, CaseIterable, Identifiable {
    case bow = "🎀"
    case star = "⭐"
    case heart = "❤️"

    var id: Self { self }

    var name: LocalizedStringResource {
        switch self {
        case .bow: "Bow"
        case .star: "Star"
        case .heart: "Heart"
        }
    }
}

struct CelebrationPicker: View {
    @AppStorage("selectedCelebration") private var selection = Celebration.bow
    @AppStorage("reduceCelebrationMotion") private var reduceCelebrationMotion = false
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @State private var previewStartedAt: Date?

    var body: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 12)], spacing: 12) {
                ForEach(Celebration.allCases) { celebration in
                    Button {
                        selection = celebration
                        previewStartedAt = .now
                    } label: {
                        tile(for: celebration)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(celebration.name))
                    .accessibilityAddTraits(selection == celebration ? .isSelected : [])
                }
            }

            if let previewStartedAt {
                TimelineView(.animation(paused: reduceMotion)) { timeline in
                    CelebrationEffect(
                        celebration: selection,
                        elapsed: timeline.date.timeIntervalSince(previewStartedAt),
                        reduceMotion: reduceMotion,
                        accessibilityName: Text("\(Text(selection.name)) preview")
                    )
                }
                .frame(height: 124)
                .task(id: previewStartedAt) {
                    try? await Task.sleep(for: .seconds(CelebrationEffect.duration))
                    guard !Task.isCancelled else { return }
                    self.previewStartedAt = nil
                }
            }
        }
    }

    private var reduceMotion: Bool {
        reduceCelebrationMotion || accessibilityReduceMotion
    }

    private func tile(for celebration: Celebration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 16)

        return Text(celebration.rawValue)
            .font(.system(size: 46))
            .frame(maxWidth: .infinity, minHeight: 90)
            .background(.quaternary, in: shape)
            .contentShape(shape)
            .overlay {
                if selection == celebration {
                    shape.strokeBorder(Color.accentColor, lineWidth: 4)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if selection == celebration {
                    Image(systemName: "checkmark")
                        .font(.subheadline.bold())
                        .padding(6)
                        .foregroundStyle(.white)
                        .background(Color.accentColor, in: Circle())
                        .padding(6)
                        .accessibilityHidden(true)
                }
            }
    }
}
