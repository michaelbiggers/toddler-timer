import FoundationModels
import UIKit

enum ArtworkName {
    static let limit = 24

    static func isValid(_ name: String) -> Bool {
        !name.isEmpty && name.count <= limit && !name.contains(where: \.isNewline)
    }

    static func suggestion(for image: UIImage) async -> String? {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-UITestPhotoPicker") {
            guard let index = arguments.firstIndex(of: "-UITestName"),
                  let mode = arguments.dropFirst(index + 1).first else { return nil }
            if mode == "failure" { return nil }
            if image == UIImage(named: "Fox") { return "Little Fox" }
            if image == UIImage(named: "Meadow") {
                if mode == "late" {
                    // Simulate a provider that finishes even after cancellation.
                    await Task.detached { try? await Task.sleep(for: .seconds(3)) }.value
                }
                return "Sunny Field"
            }
            return nil
        }
        #endif

        guard #available(iOS 27, *), SystemLanguageModel.default.isAvailable,
              let picture = CIImage(image: image, options: [.applyOrientationProperty: true]) else { return nil }
        let session = LanguageModelSession(model: SystemLanguageModel.default)
        let response = try? await session.respond {
            "Give this picture a child-friendly descriptive title of one to three words, at most \(limit) characters. Return only the title without quotes."
            Attachment(picture)
        }
        guard let title = response?.content.trimmingCharacters(in: .whitespacesAndNewlines),
              isValid(title) else { return nil }
        return title
    }
}
