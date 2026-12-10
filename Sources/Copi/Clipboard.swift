import AppKit
import Observation

struct Item: Codable, Identifiable, Equatable {
    var id = UUID()
    var date = Date()
    var text: String?
    var image: Data?  // PNG
    var files: [String]?  // file paths

    func sameContent(as other: Item) -> Bool {
        text == other.text && image == other.image && files == other.files
    }

    /// Label shown under the tile.
    @MainActor var title: String {
        if let files, let first = files.first {
            let name = (first as NSString).lastPathComponent
            return files.count > 1 ? "\(name) +\(files.count - 1)" : name
        }
        if image != nil { return L(.image) }
        if let text, let url = URL(string: text.trimmingCharacters(in: .whitespacesAndNewlines)),
           url.scheme?.hasPrefix("http") == true, let host = url.host() {
            return host
        }
        return L(.text)
    }
}

@MainActor @Observable
final class Clipboard {
    nonisolated static let limit = 200
    private(set) var items: [Item] = []
    /// When off, copies are ignored (header switch, like Wi‑Fi's on/off).
    private(set) var accessBlocked = false
    static let privacySettings = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Pasteboard")!

    var isRecording = UserDefaults.standard.object(forKey: "isRecording") as? Bool ?? true {
        didSet { UserDefaults.standard.set(isRecording, forKey: "isRecording") }
    }

    @ObservationIgnored private var lastChange = NSPasteboard.general.changeCount
    @ObservationIgnored private var pendingChange = -1
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Copi", isDirectory: true)  // pre-rename name; kept so existing history survives
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("history.json")
        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONDecoder().decode([Item].self, from: data) {
            items = saved
        }
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.poll() }
        }
    }

    // MARK: - Pasteboard

    private func poll() {
        let pb = NSPasteboard.general
        // macOS 15.4+ can ask before, or block, reading the pasteboard (Paste from Other Apps).
        if #available(macOS 15.4, *) {
            let blocked = pb.accessBehavior == .ask || pb.accessBehavior == .alwaysDeny
            if blocked != accessBlocked { accessBlocked = blocked }
        }
        guard pb.changeCount != lastChange else { return }
        // Writers clear first, then write without bumping changeCount; wait one tick so we don't read half-written contents.
        guard pendingChange == pb.changeCount else { pendingChange = pb.changeCount; return }
        lastChange = pb.changeCount
        guard isRecording else { return }

        // Password managers mark secrets with these types (nspasteboard.org); never store them.
        let skip: Set<String> = ["org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType"]
        if pb.types?.contains(where: { skip.contains($0.rawValue) }) == true { return }

        // Files first: Finder also puts the file name as plain text on the pasteboard.
        if let urls = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL],
           !urls.isEmpty {
            add(Item(files: urls.map(\.path)))
        } else if let s = pb.string(forType: .string), !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            add(Item(text: s))
        } else if let img = NSImage(pasteboard: pb), let tiff = img.tiffRepresentation,
                  let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) {
            add(Item(image: png))
        }
    }

    func copy(_ item: Item) {
        let pb = NSPasteboard.general
        pb.clearContents()
        if let files = item.files {
            pb.writeObjects(files.map { URL(fileURLWithPath: $0) as NSURL })
        } else if let text = item.text {
            pb.setString(text, forType: .string)
        } else if let data = item.image, let img = NSImage(data: data) {
            pb.writeObjects([img])
        }
        lastChange = pb.changeCount  // don't re-capture our own write
        add(item)
    }

    // MARK: - History

    private func add(_ item: Item) {
        items = Self.inserting(item, into: items)
        save()
    }

    func delete(_ item: Item) {
        items.removeAll { $0.id == item.id }
        save()
    }

    func clear() {
        items = []
        save()
    }

    // shortcut: images live base64-encoded inside one JSON file; move them to separate files if history gets large.
    private func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    /// New item goes on top; an existing copy of the same content moves up instead of duplicating.
    nonisolated static func inserting(_ item: Item, into items: [Item]) -> [Item] {
        var new = items.filter { !$0.sameContent(as: item) }
        var top = item
        top.date = Date()
        new.insert(top, at: 0)
        return Array(new.prefix(limit))
    }

    nonisolated static func selfCheck() {
        var list: [Item] = []
        list = inserting(Item(text: "a"), into: list)
        list = inserting(Item(text: "b"), into: list)
        list = inserting(Item(text: "a"), into: list)
        precondition(list.map(\.text) == ["a", "b"], "dedupe should move 'a' to top")
        for i in 0..<(limit + 10) { list = inserting(Item(text: "\(i)"), into: list) }
        precondition(list.count == limit, "history should be capped at \(limit)")
        precondition(list.first?.text == "\(limit + 9)", "newest should be first")
        print("self-check OK")
    }
}
