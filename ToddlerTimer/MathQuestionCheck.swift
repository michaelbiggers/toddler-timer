import SwiftUI

private struct MathQuestion: Equatable {
    let left: Int
    let right: Int
    private(set) var answers: [Int]
    var product: Int { left * right }

    private init(_ left: Int, _ right: Int, _ first: Int, _ second: Int) {
        self.left = left
        self.right = right
        answers = [left * right, first, second]
    }

    private static let bank: [Self] = [
        .init(6, 7, 36, 48), .init(8, 9, 64, 81), .init(3, 4, 16, 15), .init(3, 6, 21, 15),
        .init(3, 7, 18, 24), .init(3, 8, 27, 21), .init(3, 9, 24, 36), .init(4, 4, 12, 20),
        .init(4, 6, 28, 20), .init(4, 7, 32, 24), .init(4, 8, 28, 36), .init(4, 9, 32, 45),
        .init(5, 7, 30, 40), .init(5, 8, 45, 35), .init(6, 6, 30, 42), .init(6, 8, 42, 54),
        .init(6, 9, 48, 63), .init(7, 7, 42, 56), .init(7, 8, 49, 63), .init(7, 9, 56, 72),
        .init(8, 8, 56, 72), .init(9, 9, 72, 90)
    ]

    @MainActor private static var lastIndex: Int?

    @MainActor static func next() -> Self {
        var index = bank.indices.filter { $0 != lastIndex }.randomElement()!
        #if DEBUG
        if ProcessInfo.processInfo.environment["UITestMathQuestions"] == "1" {
            index = lastIndex == 0 ? 1 : 0
        }
        #endif
        lastIndex = index
        var question = bank[index]
        question.answers.shuffle()
        return question
    }
}

struct MathQuestionCheck: View {
    let onSuccess: () -> Void
    let onCancel: () -> Void
    var explanation: String?
    @State private var question: MathQuestion?
    @State private var retrying = false
    @AccessibilityFocusState private var focused: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(retrying ? "Try again" : "Parental gate")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                if let explanation { Text(explanation) }
                if let question {
                    Text("\(question.left) × \(question.right) = ?")
                        .font(.largeTitle.bold())
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel("What is \(question.left) times \(question.right)?")
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($focused)
                    let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
                    layout {
                        ForEach(question.answers, id: \.self) { answer in
                            Button {
                                guard !retrying, self.question == question else { return }
                                if answer == question.product {
                                    onSuccess()
                                } else {
                                    retrying = true
                                    self.question = .next()
                                    focused = true
                                }
                            } label: {
                                Text("\(answer)").font(.title2.bold()).frame(maxWidth: .infinity, minHeight: 44)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Color.accentColor)
                        }
                    }
                    .disabled(retrying)
                    .task(id: retrying) {
                        guard retrying else { return }
                        try? await Task.sleep(for: .milliseconds(800))
                        if !Task.isCancelled { retrying = false }
                    }
                }
                Button("Cancel", role: .cancel, action: onCancel)
                    .frame(minHeight: 44)
            }
            .padding(24)
            .multilineTextAlignment(.center)
        }
        .onAppear { if question == nil { question = .next() } }
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.medium, .large])
    }
}
