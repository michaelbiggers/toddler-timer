import SwiftUI

struct Celebration: RawRepresentable, Identifiable, Equatable {
    static let bow = Celebration("🎀", "Bow")

    static let choices: [Celebration] = [
        bow,
        .init("⭐", "Star"),
        .init("❤️", "Heart"),

        // Parties and birthdays
        .init("🎈", "Balloon"),
        .init("🎉", "Party Popper"),
        .init("🎊", "Confetti Ball"),
        .init("🥳", "Party Face"),
        .init("🎁", "Wrapped Gift"),
        .init("🎂", "Birthday Cake"),
        .init("🧁", "Cupcake"),
        .init("🕯️", "Candle"),
        .init("🪅", "Piñata"),
        .init("🪩", "Disco Ball"),
        .init("🎆", "Fireworks"),
        .init("🎇", "Sparkler"),
        .init("🍭", "Lollipop"),
        .init("🍬", "Candy"),

        // Wins and applause
        .init("🎯", "Bullseye"),
        .init("🏆", "Trophy"),
        .init("🏅", "Sports Medal"),
        .init("🥇", "Gold Medal"),
        .init("🥈", "Silver Medal"),
        .init("🥉", "Bronze Medal"),
        .init("🏵️", "Rosette"),
        .init("🎓", "Graduation Cap"),
        .init("💯", "Hundred Points"),
        .init("✅", "Check Mark"),
        .init("👏", "Clapping Hands"),
        .init("🙌", "Raised Hands"),
        .init("👍", "Thumbs Up"),
        .init("✌️", "Victory Sign"),

        // Music and dancing
        .init("💃", "Woman Dancing"),
        .init("🕺", "Man Dancing"),
        .init("👯", "People with Bunny Ears"),
        .init("🩰", "Ballet Shoes"),
        .init("🎵", "Musical Note"),
        .init("🎶", "Musical Notes"),
        .init("🥁", "Drum"),
        .init("🎺", "Trumpet"),
        .init("🪇", "Maracas"),
        .init("🎤", "Microphone"),

        // Magic and sky
        .init("🦄", "Unicorn"),
        .init("🪄", "Magic Wand"),
        .init("🔮", "Crystal Ball"),
        .init("🧚", "Fairy"),
        .init("🧙", "Wizard"),
        .init("🧞", "Genie"),
        .init("🐉", "Dragon"),
        .init("👑", "Crown"),
        .init("💎", "Gem"),
        .init("🌟", "Glowing Star"),
        .init("🌠", "Shooting Star"),
        .init("✨", "Sparkles"),
        .init("💫", "Swirling Star"),
        .init("☄️", "Comet"),
        .init("🌈", "Rainbow"),
        .init("🔥", "Fire"),

        // Hearts and happy faces
        .init("🩷", "Pink Heart"),
        .init("🧡", "Orange Heart"),
        .init("💛", "Yellow Heart"),
        .init("💚", "Green Heart"),
        .init("🩵", "Light Blue Heart"),
        .init("💙", "Blue Heart"),
        .init("💜", "Purple Heart"),
        .init("🤎", "Brown Heart"),
        .init("🖤", "Black Heart"),
        .init("🩶", "Gray Heart"),
        .init("🤍", "White Heart"),
        .init("💕", "Two Hearts"),
        .init("💞", "Revolving Hearts"),
        .init("💓", "Beating Heart"),
        .init("💗", "Growing Heart"),
        .init("💖", "Sparkling Heart"),
        .init("💝", "Heart with Ribbon"),
        .init("💘", "Heart with Arrow"),
        .init("💟", "Heart Decoration"),
        .init("❤️‍🔥", "Heart on Fire"),
        .init("🫶", "Heart Hands"),
        .init("🤩", "Star-Struck Face"),
        .init("😍", "Heart Eyes"),
        .init("🥰", "Smiling Face with Hearts"),
        .init("😄", "Smiling Face"),

        // Flowers and holidays
        .init("💐", "Bouquet"),
        .init("🌻", "Sunflower"),
        .init("🌸", "Cherry Blossom"),
        .init("🌺", "Hibiscus"),
        .init("🌹", "Rose"),
        .init("🦋", "Butterfly"),
        .init("🍀", "Four Leaf Clover"),
        .init("🎃", "Jack-o’-Lantern"),
        .init("🎄", "Christmas Tree"),
        .init("🕎", "Menorah"),
        .init("🪔", "Diya Lamp"),
        .init("🎏", "Carp Streamer"),
        .init("🎋", "Tanabata Tree"),
        .init("🧧", "Red Envelope")
    ]

    let rawValue: String
    let name: LocalizedStringResource

    var id: String { rawValue }

    init?(rawValue: String) {
        guard let choice = Self.choices.first(where: { $0.rawValue == rawValue }) else { return nil }
        self = choice
    }

    private init(_ emoji: String, _ name: LocalizedStringResource) {
        self.rawValue = emoji
        self.name = name
    }
}

struct CelebrationPicker: View {
    let columns: [GridItem]

    @AppStorage("selectedCelebration") private var selection = Celebration.bow
    @AppStorage("reduceCelebrationMotion") private var reduceCelebrationMotion = false
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @State private var previewStartedAt: Date?

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Celebration.choices) { celebration in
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
            .padding(20)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let previewStartedAt {
                TimelineView(.animation(paused: reduceMotion)) { timeline in
                    CelebrationEffect(
                        celebration: selection,
                        elapsed: timeline.date.timeIntervalSince(previewStartedAt),
                        reduceMotion: reduceMotion,
                        accessibilityName: Text("\(Text(selection.name)) preview")
                    )
                }
                .frame(maxWidth: 520)
                .frame(height: 124)
                .clipped()
                .frame(maxWidth: .infinity)
                .background(.regularMaterial)
                .allowsHitTesting(false)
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
            .font(.system(size: 36))
            .frame(maxWidth: .infinity, minHeight: 64)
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
