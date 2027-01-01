import UIKit

struct CustomPiece: Identifiable {
    struct Record: Codable {
        let id: UUID
        let kind: Artwork.Kind
        let name: String
        let file: UUID

        func url(in directory: URL) -> URL {
            directory.appending(path: file.uuidString + ".jpg")
        }
    }

    let record: Record
    let image: UIImage

    var id: UUID { record.id }
    var revision: UUID { record.file }
    var name: String { record.name }

    var artwork: Artwork {
        Artwork(asset: id.uuidString, name: name, kind: record.kind, origin: .custom(image))
    }
}

@MainActor
struct CustomArtworkLibrary {
    private let directory: URL
    private var pieces: [CustomPiece] = []
    private(set) var incomplete = false
    private(set) var cleanupPending = false

    init() {
        var root = URL.applicationSupportDirectory.appending(path: "CustomArtwork")
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-UITestPreferencesSuite"), args.indices.contains(i + 1) {
            root = root.appending(path: Data(args[i + 1].utf8).base64EncodedString())
        }
        #endif
        directory = root
        let index = root.appending(path: "index.json")
        do {
            let records = try JSONDecoder().decode([CustomPiece.Record].self, from: Data(contentsOf: index))
            for record in records {
                if let image = UIImage(contentsOfFile: record.url(in: root).path) {
                    pieces.append(CustomPiece(record: record, image: image))
                } else {
                    incomplete = true
                }
            }
            if !incomplete { cleanUnreferencedImages() }
        } catch CocoaError.fileReadNoSuchFile {
            // A missing index with existing images may indicate an interrupted restore.
            do {
                let files = try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
                incomplete = files.contains { $0.pathExtension == "jpg" }
            } catch CocoaError.fileReadNoSuchFile {
                // First launch.
            } catch {
                incomplete = true
            }
        } catch {
            incomplete = true
        }
    }

    // Retry interrupted replacements and deletions only with a complete, committed index.
    private mutating func cleanUnreferencedImages() {
        let manager = FileManager.default
        let retained = Set(pieces.map(\.revision))
        cleanupPending = false
        do {
            let files = try manager.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.isRegularFileKey])
            for file in files where file.pathExtension == "jpg" {
                guard let revision = UUID(uuidString: file.deletingPathExtension().lastPathComponent),
                      !retained.contains(revision) else { continue }
                do {
                    guard try file.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else { continue }
                    try manager.removeItem(at: file)
                } catch {
                    cleanupPending = true
                }
            }
        } catch {
            cleanupPending = true
        }
    }

    func items(for kind: Artwork.Kind) -> [CustomPiece] {
        pieces.filter { $0.record.kind == kind }
    }

    mutating func save(_ image: UIImage, name: String, kind: Artwork.Kind,
                       replacing original: CustomPiece?, access: ArtworkAccess) -> Bool {
        let count = items(for: kind).count
        let position: Int
        if let original {
            guard count <= access.customLimit, original.record.kind == kind,
                  let index = pieces.firstIndex(where: { $0.revision == original.revision }) else { return false }
            position = index
        } else {
            guard count < access.customLimit else { return false }
            position = pieces.endIndex
        }
        guard !incomplete,
              let data = timerCopy(image, kind: kind), let approved = UIImage(data: data) else { return false }
        let record = CustomPiece.Record(id: original?.id ?? UUID(), kind: kind, name: name, file: UUID())
        let file = record.url(in: directory)
        var updated = pieces
        let replacement = CustomPiece(record: record, image: approved)
        if original == nil {
            updated.append(replacement)
        } else {
            updated[position] = replacement
        }
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: file, options: .atomic)
            try commit(updated)
            return true
        } catch {
            do {
                try FileManager.default.removeItem(at: file)
            } catch CocoaError.fileNoSuchFile {
                // The attempted write did not create a file.
            } catch {
                cleanupPending = true
            }
            return false
        }
    }

    mutating func delete(_ piece: CustomPiece) throws {
        guard let index = pieces.firstIndex(where: { $0.revision == piece.revision }) else {
            throw CocoaError(.fileNoSuchFile)
        }
        var updated = pieces
        updated.remove(at: index)
        try commit(updated)
    }

    private mutating func commit(_ updated: [CustomPiece]) throws {
        guard !incomplete else { throw CocoaError(.fileReadCorruptFile) }
        let data = try JSONEncoder().encode(updated.map(\.record))
        try data.write(to: directory.appending(path: "index.json"), options: .atomic)
        pieces = updated
        cleanUnreferencedImages()
    }

    // Drawing into a fresh bitmap applies orientation without copying the source metadata.
    private func timerCopy(_ image: UIImage, kind: Artwork.Kind) -> Data? {
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }
        let scale = kind == .image ? 1200 / min(size.width, size.height) : 2560 / max(size.width, size.height)
        let drawn = CGSize(width: size.width * scale, height: size.height * scale)
        let canvas = kind == .image ? CGSize(width: 1200, height: 1200) : drawn
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: canvas, format: format).jpegData(withCompressionQuality: 0.9) { _ in
            image.draw(in: CGRect(x: (canvas.width - drawn.width) / 2, y: (canvas.height - drawn.height) / 2,
                                  width: drawn.width, height: drawn.height))
        }
    }
}

extension ArtworkAccess {
    var customLimit: Int { owned.contains(.classic) ? 8 : 1 }
}
