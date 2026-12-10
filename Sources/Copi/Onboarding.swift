import AppKit
import SwiftUI

// First-launch tour, built like SoundPath's OnboardingView: icon colours, sliding pages, pill buttons.

/// Colours of the app icon: graphite, coral and cream.
private enum Brand {
    static let graphiteTop = Color(red: 0x2b / 255, green: 0x2e / 255, blue: 0x36 / 255)
    static let graphiteBottom = Color(red: 0x15 / 255, green: 0x17 / 255, blue: 0x1b / 255)
    static let coral = Color(red: 1, green: 0x6b / 255, blue: 0x3d / 255)
    static let cream = Color(red: 0xf4 / 255, green: 0xef / 255, blue: 0xe6 / 255)
}

struct OnboardingView: View {
    static let size = CGSize(width: 720, height: 540)
    nonisolated static let doneKey = "onboardingDone"

    let clipboard: Clipboard
    /// Called by "Get started" on the last page.
    let finish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0
    @State private var movingForward = true
    @State private var pasteOn = AutoPaste.isOn && AutoPaste.isTrusted

    private struct Page { let art: Art; let title: K; let body: K }
    private enum Art { case icon, tiles, find, paste, privacy }

    private let pages = [
        Page(art: .icon, title: .onbWelcomeTitle, body: .onbWelcomeBody),
        Page(art: .tiles, title: .onbCopiesTitle, body: .onbCopiesBody),
        Page(art: .find, title: .onbFindTitle, body: .onbFindBody),
        Page(art: .paste, title: .onbPasteTitle, body: .onbPasteBody),
        Page(art: .privacy, title: .onbPrivacyTitle, body: .onbPrivacyBody),
    ]

    private var lastPage: Int { pages.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                pageView(pages[page])
                    .id(page)
                    .transition(reduceMotion ? .opacity : .asymmetric(
                        insertion: .move(edge: movingForward ? .trailing : .leading).combined(with: .opacity),
                        removal: .move(edge: movingForward ? .leading : .trailing).combined(with: .opacity)))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()

            footer
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { background }
        .ignoresSafeArea()  // the background runs under the transparent title bar
        .foregroundStyle(Brand.cream)
        .tint(Brand.coral)
        // Granting Accessibility happens in System Settings; coming back activates CoPi.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            pasteOn = AutoPaste.isOn && AutoPaste.isTrusted
        }
    }

    private var background: some View {
        ZStack {
            LinearGradient(colors: [Brand.graphiteTop, Brand.graphiteBottom], startPoint: .top, endPoint: .bottom)
            // The icon's faint dot grid.
            Canvas { context, size in
                for x in stride(from: 32.0, to: size.width, by: 48) {
                    for y in stride(from: 32.0, to: size.height, by: 48) {
                        context.fill(Path(ellipseIn: CGRect(x: x - 2, y: y - 2, width: 4, height: 4)),
                                     with: .color(Brand.cream.opacity(0.06)))
                    }
                }
            }
        }
    }

    // MARK: Pages

    private func pageView(_ page: Page) -> some View {
        VStack(spacing: 22) {
            art(page.art).frame(height: 200)
            VStack(spacing: 12) {
                Text(L(page.title)).font(.system(size: 32, weight: .semibold)).multilineTextAlignment(.center)
                Text(L(page.body))
                    .font(.system(size: 17))
                    .foregroundStyle(Brand.cream.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 480)
            }
            if page.art == .paste {
                if pasteOn {
                    Label(L(.onbPasteOn), systemImage: "checkmark.circle.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Brand.coral)
                        .frame(height: 44)
                } else {
                    Button(L(.onbAllowPaste)) {
                        UserDefaults.standard.set(true, forKey: AutoPaste.defaultsKey)
                        if AutoPaste.isTrusted { pasteOn = true } else { AutoPaste.requestPermission() }
                    }
                    .buttonStyle(PillButtonStyle(filled: false))
                }
            }
            if page.art == .privacy, clipboard.accessBlocked {
                Button(L(.openPrivacy)) { NSWorkspace.shared.open(Clipboard.privacySettings) }
                    .buttonStyle(PillButtonStyle(filled: false))
            }
        }
        .padding(.horizontal, 56)
    }

    @ViewBuilder private func art(_ art: Art) -> some View {
        switch art {
        case .icon: Image(nsImage: NSApp.applicationIconImage).resizable().scaledToFit().frame(width: 190, height: 190)
        case .tiles: TilesArt()
        case .find: FindArt()
        case .paste: PasteArt(on: pasteOn)
        case .privacy: PrivacyArt(warning: clipboard.accessBlocked)
        }
    }

    // MARK: Footer

    private var footer: some View {
        HStack {
            Button(L(.onbBack)) { go(to: page - 1) }
                .buttonStyle(.plain)
                .font(.system(size: 15))
                .foregroundStyle(Brand.cream.opacity(0.65))
                .opacity(page == 0 ? 0 : 1)
                .disabled(page == 0)
                .frame(width: 140, alignment: .leading)
            Spacer()
            HStack(spacing: 8) {
                ForEach(0...lastPage, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? Brand.coral : Brand.cream.opacity(0.22))
                        .frame(width: index == page ? 22 : 8, height: 8)
                }
            }
            .animation(.snappy(duration: 0.3), value: page)
            .accessibilityHidden(true)
            Spacer()
            Button(L(page == lastPage ? .onbDone : .onbNext)) {
                if page == lastPage { finish() } else { go(to: page + 1) }
            }
            .buttonStyle(PillButtonStyle(filled: true))
            .keyboardShortcut(.defaultAction)
            .frame(width: 140, alignment: .trailing)
        }
        .padding(.horizontal, 36)
        .padding(.bottom, 30)
        .padding(.top, 8)
    }

    private func go(to target: Int) {
        guard (0...lastPage).contains(target) else { return }
        movingForward = target > page
        withAnimation(reduceMotion ? .easeInOut(duration: 0.15) : .snappy(duration: 0.35)) { page = target }
    }
}

// MARK: - Pieces

/// Coral pill (primary) or cream outline (secondary).
private struct PillButtonStyle: ButtonStyle {
    let filled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(filled ? Brand.graphiteBottom : Brand.cream)
            .padding(.horizontal, 26)
            .padding(.vertical, 11)
            .background {
                if filled {
                    Capsule().fill(Brand.coral)
                } else {
                    Capsule().strokeBorder(Brand.cream.opacity(0.4), lineWidth: 1.5)
                }
            }
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// The panel's tile grid in miniature, one tile picked.
private struct TilesArt: View {
    private let symbols = ["doc.text.fill", "photo.fill", "link", "folder.fill", "text.alignleft", "music.note"]

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(84), spacing: 18), count: 3), spacing: 18) {
            ForEach(symbols.indices, id: \.self) { index in
                let picked = index == 1
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Brand.cream.opacity(picked ? 0.9 : 0.12))
                    .frame(width: 84, height: 84)
                    .overlay(Image(systemName: symbols[index]).font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(picked ? Brand.graphiteBottom : Brand.cream.opacity(0.7)))
                    .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous)
                        .strokeBorder(picked ? Brand.coral : .clear, lineWidth: 4).padding(-6))
            }
        }
    }
}

/// A search field over the keys that drive the panel.
private struct FindArt: View {
    var body: some View {
        VStack(spacing: 30) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass").font(.system(size: 22, weight: .semibold))
                Text(verbatim: "netflix").font(.system(size: 22, weight: .medium))
                Capsule().fill(Brand.coral).frame(width: 3, height: 26)
                Spacer()
            }
            .padding(.horizontal, 22)
            .frame(width: 340, height: 56)
            .background(Capsule().fill(Brand.cream.opacity(0.12)))

            HStack(spacing: 14) {
                key("arrow.up", filled: false)
                key("arrow.down", filled: false)
                key("return", filled: true)
            }
        }
    }

    private func key(_ symbol: String, filled: Bool) -> some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(filled ? Brand.coral : Brand.cream.opacity(0.14))
            .frame(width: filled ? 96 : 62, height: 62)
            .overlay(Image(systemName: symbol).font(.system(size: 24, weight: .semibold))
                .foregroundStyle(filled ? Brand.graphiteBottom : Brand.cream))
    }
}

/// ⌘ and V keys, with a coral badge once pasting is allowed.
private struct PasteArt: View {
    let on: Bool

    var body: some View {
        HStack(spacing: 14) {
            key(Image(systemName: "command"))
            key(Text(verbatim: "V"))
        }
        .overlay(alignment: .topTrailing) {
            if on {
                Circle().fill(Brand.coral).frame(width: 46, height: 46)
                    .overlay(Image(systemName: "checkmark")
                        .font(.system(size: 22, weight: .bold)).foregroundStyle(Brand.graphiteBottom))
                    .overlay(Circle().strokeBorder(Brand.graphiteBottom, lineWidth: 5))
                    .offset(x: 18, y: -18)
            }
        }
    }

    private func key(_ label: some View) -> some View {
        RoundedRectangle(cornerRadius: 26, style: .continuous)
            .fill(Brand.cream.opacity(0.12))
            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Brand.cream.opacity(0.18), lineWidth: 1.5))
            .frame(width: 120, height: 120)
            .overlay(label.font(.system(size: 52, weight: .semibold)).foregroundStyle(Brand.cream))
    }
}

/// A shield on a card; an orange badge when macOS limits clipboard access.
private struct PrivacyArt: View {
    let warning: Bool

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(Brand.cream.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .strokeBorder(Brand.cream.opacity(0.18), lineWidth: 1.5))
                .frame(width: 150, height: 150)
                .overlay(Image(systemName: "lock.shield.fill").font(.system(size: 64)).foregroundStyle(Brand.cream))
            Circle().fill(Brand.coral).frame(width: 46, height: 46)
                .overlay(Image(systemName: warning ? "exclamationmark" : "checkmark")
                    .font(.system(size: 22, weight: .bold)).foregroundStyle(Brand.graphiteBottom))
                .overlay(Circle().strokeBorder(Brand.graphiteBottom, lineWidth: 5))
                .offset(x: 12, y: 12)
        }
        .frame(width: 170, height: 170)
    }
}
