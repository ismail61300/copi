import QuickLookThumbnailing
import SwiftUI

/// Shared with SoundPath: concentric corners, a container's radius = its content's radius + the padding between them.
enum Metrics {
    static let panelPadding: CGFloat = 12
    static let containerPadding: CGFloat = 8
    /// Round controls and pills (search field).
    static let controlSize: CGFloat = 30
    /// Cards inside the panel: 15 + 8 = 23.
    static let cardRadius: CGFloat = controlSize / 2 + containerPadding
    /// The panel around the cards: 23 + 12 = 35.
    static let panelRadius: CGFloat = cardRadius + panelPadding
    /// 3 tiles of 108 + 2 gaps of 8, card padding, panel padding.
    static let panelWidth: CGFloat = 3 * 108 + 2 * 8 + 2 * containerPadding + 2 * panelPadding
}

/// SoundPath-style panel: header, search, grid of preview tiles with names underneath.
struct HistoryView: View {
    let clipboard: Clipboard
    let open: (AppWindow) -> Void
    @State private var query = ""
    @State private var selection: Item.ID?
    /// Set only by keyboard moves: hovering a half-visible tile must not scroll the grid under the pointer.
    @State private var scrollTarget: Item.ID?
    @FocusState private var searchFocused: Bool
    @AppStorage(Shortcut.defaultsKey) private var shortcutJSON = ""

    private static let columns = 3
    private let grid = Array(repeating: GridItem(.fixed(108), spacing: 8), count: columns)

    private var filtered: [Item] {
        guard !query.isEmpty else { return clipboard.items }
        return clipboard.items.filter {
            $0.text?.localizedCaseInsensitiveContains(query) == true
                || $0.title.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            header
            searchField

            if !clipboard.isRecording {
                Label(L(.paused), systemImage: "pause.circle")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
            }

            if clipboard.accessBlocked {
                Button { NSWorkspace.shared.open(Clipboard.privacySettings) } label: {
                    Label(L(.accessBlocked), systemImage: "exclamationmark.triangle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 4)
                }
                .buttonStyle(.plain)
            }

            Group {
                if filtered.isEmpty {
                    ContentUnavailableView(
                        query.isEmpty ? L(.emptyTitle) : L(.noResults),
                        systemImage: query.isEmpty ? "paperclip" : "magnifyingglass",
                        description: Text(query.isEmpty ? L(.emptyBody) : L(.noResultsBody, query))
                    )
                } else {
                    tiles
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(Metrics.containerPadding)
            .background(RoundedRectangle(cornerRadius: Metrics.cardRadius, style: .continuous)
                .fill(Color.primary.opacity(0.05)))
        }
        .padding(Metrics.panelPadding)
        .frame(width: Metrics.panelWidth, height: 560)
        .onAppear {
            selectFirst()
            searchFocused = true
        }
        .onChange(of: query) { selectFirst() }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            selectFirst()
            searchFocused = true
        }
    }

    private var header: some View {
        HStack(spacing: 0) {
            Text("CoPi")
                .font(.system(size: 17, weight: .semibold))
                .padding(.leading, 12)
            Spacer()
            Menu {
                Button(L(.settings)) { open(.settings) }
                    .keyboardShortcut(",")
                Button(L(.clearHistory)) { clipboard.clear() }
                    .disabled(clipboard.items.isEmpty)
                Divider()
                Picker(L(.language), selection: languageChoice) {
                    Text(L(.systemLanguage)).tag(Lang?.none)
                    Divider()
                    ForEach(Lang.allCases) { Text($0.nativeName).tag(Lang?.some($0)) }
                }
                Divider()
                helpMenu
                Button(L(.about)) { open(.about) }
                Divider()
                Button(L(.quit)) { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 30, height: 28)
            }
            .menuStyle(.button)
            .menuIndicator(.hidden)
            .buttonStyle(.plain)
            .fixedSize()
            .padding(.trailing, 5)
            .help(L(.options))
            .accessibilityLabel(L(.options))
        }
        .padding(.top, 2)
        // Panel-wide shortcuts; the menu's own shortcuts only fire while it is open.
        .background {
            Group {
                Button("") { if let item = selectedItem { clipboard.delete(item) } }
                    .keyboardShortcut(.delete, modifiers: .command)
                Button("") { open(.settings) }
                    .keyboardShortcut(",")
                Button("") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
            }
            .hidden()
        }
    }

    private static let repo = URL(string: "https://github.com/ismail61300/copi")!

    private var helpMenu: some View {
        Menu(L(.help)) {
            Button(L(.github)) { NSWorkspace.shared.open(Self.repo) }
            Button(L(.reportIssue)) { NSWorkspace.shared.open(Self.repo.appending(path: "issues")) }
            Divider()
            shortcutList.disabled(true)
        }
    }

    /// Shortcut reference: disabled rows, the menu draws the key glyphs on the right.
    @ViewBuilder private var shortcutList: some View {
        Button(L(.copyAgain)) {}
            .keyboardShortcut(.return, modifiers: [])
        Button(L(.delete)) {}
            .keyboardShortcut(.delete, modifiers: .command)
        Button(L(.closePanel)) {}
            .keyboardShortcut(.escape, modifiers: [])
        if let shortcut = Shortcut(json: shortcutJSON) {
            Button(L(.showHide) + "   " + shortcut.display) {}
        }
    }

    private var languageChoice: Binding<Lang?> {
        Binding(get: { L.choice }, set: { L.choice = $0 })
    }

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField(L(.search), text: $query)
                .textFieldStyle(.plain)
                .focused($searchFocused)
                .onKeyPress(keys: [.upArrow, .downArrow, .leftArrow, .rightArrow, .return, .escape]) { press in
                    handle(press.key) ? .handled : .ignored
                }
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .accessibilityLabel(L(.clearSearch))
            }
        }
        .font(.system(size: 13))
        .padding(.horizontal, 11)
        .frame(height: Metrics.controlSize)
        .background(Capsule().fill(.quaternary))
    }

    private var tiles: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVGrid(columns: grid, spacing: 14) {
                    ForEach(filtered) { item in
                        Tile(item: item, selected: item.id == selection)
                            .id(item.id)
                            .contentShape(Rectangle())
                            .onTapGesture { use(item) }
                            .onHover { if $0 { selection = item.id } }
                            .contextMenu {
                                Button(L(.copy), systemImage: "doc.on.doc") { use(item) }
                                    .disabled(item.isMissing)
                                Button(item.isPinned ? L(.unpin) : L(.pin),
                                       systemImage: item.isPinned ? "pin.slash" : "pin") { clipboard.togglePin(item) }
                                if let path = item.existingFiles?.first {
                                    Button(L(.showInFinder), systemImage: "folder") {
                                        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
                                    }
                                }
                                Divider()
                                Button(L(.delete), systemImage: "trash", role: .destructive) { clipboard.delete(item) }
                            }
                    }
                }
                .padding(.vertical, 4)
            }
            .scrollIndicators(.never)
            // Soft edges where tiles scroll out of the card.
            .mask(
                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.02),
                                       .init(color: .black, location: 0.92), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            )
            .onChange(of: scrollTarget) { _, id in
                if let id { proxy.scrollTo(id) }
            }
        }
    }

    private var selectedItem: Item? { filtered.first { $0.id == selection } }

    private func use(_ item: Item) {
        guard clipboard.copy(item) else { NSSound.beep(); return }  // its files were moved or deleted
        query = ""
        NSApp.keyWindow?.close()
        AutoPaste.pasteSoon()
    }

    private func selectFirst() {
        selection = filtered.first?.id
        scrollTarget = selection
    }

    private func move(_ delta: Int) {
        guard !filtered.isEmpty else { return }
        guard let i = filtered.firstIndex(where: { $0.id == selection }) else {
            selectFirst()
            return
        }
        selection = filtered[min(max(i + delta, 0), filtered.count - 1)].id
        scrollTarget = selection
    }

    private func handle(_ key: KeyEquivalent) -> Bool {
        // Arrows follow the reading direction, so right means "next" only in left-to-right languages.
        let forward = L.lang.isRTL ? -1 : 1
        switch key {
        case .upArrow: move(-Self.columns)
        case .downArrow: move(Self.columns)
        // Left/right move the text cursor while searching, the selection otherwise.
        case .leftArrow where query.isEmpty: move(-forward)
        case .rightArrow where query.isEmpty: move(forward)
        case .return:
            if let item = selectedItem { use(item) }
        case .escape:
            if query.isEmpty { NSApp.keyWindow?.close() } else { query = "" }
        default: return false
        }
        return true
    }
}

private struct Tile: View {
    let item: Item
    let selected: Bool
    private let shape = RoundedRectangle(cornerRadius: Metrics.cardRadius - Metrics.containerPadding, style: .continuous)

    var body: some View {
        VStack(spacing: 5) {
            if isText {
                preview
                    .frame(width: 108, height: 84)
                    .background(Color.primary.opacity(0.06), in: shape)
                    .clipShape(shape)
                    .overlay(shape.strokeBorder(selected ? AnyShapeStyle(.tint) : AnyShapeStyle(.clear), lineWidth: 2))
            } else {
                // Files, folders and images stand on their own; selection is a ring hugging the preview or icon.
                preview
                    .padding(5)
                    .frame(width: 108, height: 84)
            }

            Text(item.title)
                .font(.system(size: 12))
                .lineLimit(1)
                .truncationMode(.middle)
                .padding(.horizontal, 6)
                .padding(.vertical, 1)
                .foregroundStyle(selected ? .white : .primary)
                .background(selected ? AnyShapeStyle(.tint) : AnyShapeStyle(.clear), in: Capsule())
                .frame(maxWidth: 108)

            HStack(spacing: 3) {
                if item.isPinned { Image(systemName: "pin.fill") }
                if item.isMissing {
                    Text(L(.missingFile))
                } else {
                    Text(item.date, format: .relative(presentation: .named))
                }
            }
            .font(.system(size: 10))
            .foregroundStyle(.secondary)
            .lineLimit(1)
        }
    }

    private var isText: Bool { item.files == nil && item.png == nil }

    @ViewBuilder private var preview: some View {
        if let files = item.files, files.count > 1 {
            FileFan(paths: Array(files.prefix(3)), selected: selected)
                .opacity(item.isMissing ? 0.4 : 1)
        } else if let path = item.files?.first {
            FileThumbnail(path: path, selected: selected)
                .opacity(item.isMissing ? 0.4 : 1)
        } else if let name = item.png {
            FileThumbnail(path: Clipboard.blobURL(name).path, selected: selected)
        } else {
            Text(item.text ?? "")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .lineLimit(6)
                .padding(8)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

/// Several files copied at once: up to three previews fanned out, the first file on top.
private struct FileFan: View {
    let paths: [String]
    let selected: Bool

    /// Place in the fan, -1 (left) to 1 (right); the first file sits in the middle (or right of two).
    private func slot(_ index: Int) -> Double {
        paths.count == 2 ? [0.5, -0.5][index] : [0, -1, 1][index]
    }

    var body: some View {
        ZStack {
            ForEach(paths.indices.reversed(), id: \.self) { index in
                FileThumbnail(path: paths[index], selected: selected)
                    .frame(width: 50, height: 50)
                    .rotationEffect(.degrees(slot(index) * 10), anchor: .bottom)
                    .offset(x: slot(index) * 22)
            }
        }
    }
}

/// Quick Look thumbnail (same as Finder); falls back to the file's icon for folders or missing files.
private struct FileThumbnail: View {
    let path: String
    let selected: Bool
    @State private var thumbnail: NSImage?

    var body: some View {
        Image(nsImage: thumbnail ?? NSWorkspace.shared.icon(forFile: path))
            .resizable()
            .scaledToFit()
            .selectionRing(selected)
            .task(id: path) {
                let request = QLThumbnailGenerator.Request(
                    fileAt: URL(fileURLWithPath: path), size: CGSize(width: 108, height: 84),
                    scale: NSScreen.main?.backingScaleFactor ?? 2, representationTypes: .thumbnail)
                thumbnail = try? await QLThumbnailGenerator.shared.generateBestRepresentation(for: request).nsImage
            }
    }
}

private extension View {
    /// Accent outline that follows the preview's own silhouette (its opaque pixels: a folder's tab, an
    /// icon's rounded corners, a screenshot's straight edges) and starts exactly where the preview ends.
    /// Drawn as the preview's shape filled with the tint and nudged out in 16 directions behind it.
    /// Apply before `.task` and other side effects: the view is copied into each mask.
    @ViewBuilder func selectionRing(_ on: Bool, width: CGFloat = 2) -> some View {
        if on {
            background {
                ZStack {
                    ForEach(0..<16, id: \.self) { step in
                        let angle = Double(step) / 16 * 2 * .pi
                        Rectangle().fill(.tint)
                            .mask { self }
                            .offset(x: cos(angle) * width, y: sin(angle) * width)
                    }
                }
            }
        } else {
            self
        }
    }
}
