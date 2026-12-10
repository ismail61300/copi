import SwiftUI

@main
struct CopiApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    init() {
        if CommandLine.arguments.contains("--self-check") {
            Clipboard.selfCheck()
            Strings.selfCheck()
            precondition(UpdateChecker.isNewer("0.2.0", than: "0.1.9") && UpdateChecker.isNewer("v1.10", than: "1.9"))
            precondition(!UpdateChecker.isNewer("0.1.0", than: "0.1") && !UpdateChecker.isNewer("1.0-beta", than: "0.1"))
            func due(_ optedIn: Bool, _ atLaunch: Bool, hoursAgo: Double) -> Bool {
                UpdateChecker.shouldCheck(optedIn: optedIn, atLaunch: atLaunch, lastSuccess: 1_000_000,
                                          now: 1_000_000 + hoursAgo * 3600)
            }
            precondition(due(true, true, hoursAgo: 1) && !due(true, false, hoursAgo: 23))
            precondition(due(true, false, hoursAgo: 24) && !due(false, true, hoursAgo: 48))
            exit(0)
        }
    }

    // The UI is the status item + panel owned by AppDelegate; no windows here.
    var body: some Scene {
        Settings { EmptyView() }
    }
}

/// Own status item + panel instead of MenuBarExtra, which doesn't allow the panel's corner radius.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let clipboard = Clipboard()
    private var statusItem: NSStatusItem?
    private var windows: [AppWindow: NSWindow] = [:]
    private var appliedTheme: ThemeChoice?
    private var onboarding: NSWindow?
    private lazy var panel = Panel(rootView: AnyView(Localized {
        HistoryView(clipboard: clipboard) { [weak self] in self?.show($0) }
    }
    // Same as SoundPath: popover material drawn by SwiftUI, clipped to the panel's rounded shape.
    .background {
        PanelBackground()
            .clipShape(RoundedRectangle(cornerRadius: Metrics.panelRadius, style: .continuous))
    }))

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "paperclip", accessibilityDescription: "CoPi")
        item.button?.target = self
        item.button?.action = #selector(togglePanel)
        statusItem = item

        Task { await UpdateChecker.shared.runAutomaticChecks() }
        HotKey.shared.action = { [weak self] in self?.togglePanel() }
        applyPreferences()
        if !UserDefaults.standard.bool(forKey: OnboardingView.doneKey) { showOnboarding() }
        // Settings writes to UserDefaults; apply what needs an AppKit side effect when it changes.
        NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil,
                                               queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.applyPreferences() }
        }
    }

    /// First-launch tour, set up like SoundPath's: dark, fixed size, exactly centred. Closing it (or
    /// "Get started") marks it done; "Get started" then opens the panel to show where CoPi lives.
    private func showOnboarding() {
        let root = Localized {
            OnboardingView(clipboard: clipboard) { [weak self] in
                self?.onboarding?.close()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { self?.togglePanel() }
            }
        }
        let hosting = NSHostingController(rootView: root)
        hosting.sizingOptions = []  // the window size is fixed below, not derived from the content
        let window = NSWindow(contentViewController: hosting)
        window.title = L(.onbWindow)
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.appearance = NSAppearance(named: .darkAqua)
        window.isReleasedWhenClosed = false
        window.setContentSize(OnboardingView.size)
        // Exactly centred (NSWindow.center() sits above the middle).
        if let frame = NSScreen.main?.visibleFrame {
            window.setFrameOrigin(NSPoint(x: frame.midX - window.frame.width / 2, y: frame.midY - window.frame.height / 2))
        }
        NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: window,
                                               queue: .main) { _ in
            UserDefaults.standard.set(true, forKey: OnboardingView.doneKey)
        }
        onboarding = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    /// Idempotent and cheap: HotKey.set skips an unchanged shortcut.
    private func applyPreferences() {
        HotKey.shared.set(Shortcut.load())
        let theme = ThemeChoice.current
        if theme != appliedTheme {
            appliedTheme = theme
            NSApp.appearance = theme.nsAppearance
        }
    }

    @objc private func togglePanel() {
        if panel.isVisible { panel.close(); return }
        // The click on the icon may have just closed the panel by taking its focus; don't reopen it.
        if Date().timeIntervalSince(panel.autoClosedAt) < 0.35 { return }
        guard let button = statusItem?.button, let buttonWindow = button.window,
              let screen = buttonWindow.screen else { return }
        let anchor = buttonWindow.convertToScreen(button.convert(button.bounds, to: nil))
        let size = panel.frame.size
        let visible = screen.visibleFrame
        // Centred under the icon, kept on screen.
        let x = min(max(anchor.midX - size.width / 2, visible.minX + 8), visible.maxX - size.width - 8)
        panel.setFrameOrigin(NSPoint(x: x, y: anchor.minY - size.height - 6))
        panel.makeKeyAndOrderFront(nil)
    }

    /// Settings, Help and About as ordinary windows; the title follows the language on each show.
    func show(_ kind: AppWindow) {
        panel.close()
        let window = windows[kind] ?? makeWindow(kind)
        windows[kind] = window
        window.title = switch kind {  // set on every show so it follows the language
        case .settings: L(.settingsTitle)
        case .about: L(.about)
        }
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindow(_ kind: AppWindow) -> NSWindow {
        let root: AnyView = switch kind {
        case .settings: AnyView(SettingsView(clipboard: clipboard))
        case .about: AnyView(AboutView())
        }
        // Set up like SoundPath's Settings window: default hosting sizing. `.preferredContentSize` plus
        // title bridging loops in Update Constraints and crashes on the macOS 26+ SDK.
        let window = NSWindow(contentViewController: NSHostingController(rootView: Localized { root }))
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
        return window
    }
}

/// Transparent borderless panel; the rounded background comes from the SwiftUI root. Closes when it loses focus.
final class Panel: NSPanel {
    private(set) var autoClosedAt = Date.distantPast

    init(rootView: AnyView) {
        let host = NSHostingView(rootView: rootView)
        super.init(contentRect: NSRect(origin: .zero, size: host.fittingSize),
                   styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        level = .popUpMenu
        isReleasedWhenClosed = false
        collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        contentView = host
    }

    override var canBecomeKey: Bool { true }

    override func resignKey() {
        super.resignKey()
        guard isVisible else { return }
        autoClosedAt = Date()
        close()
    }
}

private struct PanelBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .popover
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {}
}
