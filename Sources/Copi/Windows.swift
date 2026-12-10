import ServiceManagement
import SwiftUI

enum AppWindow: CaseIterable {
    case settings, about
}

/// One page of grouped forms, laid out like SoundPath's Settings.
struct SettingsView: View {
    let clipboard: Clipboard
    @AppStorage(Shortcut.defaultsKey) private var shortcutJSON = ""
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @AppStorage(UpdateChecker.autoKey) private var updateAuto = false
    @AppStorage(ThemeChoice.defaultsKey) private var theme = ThemeChoice.system.rawValue
    @AppStorage(AccentChoice.defaultsKey) private var accent = AccentChoice.system.rawValue
    @AppStorage(AutoPaste.defaultsKey) private var autoPaste = false
    @State private var pasteAllowed = AutoPaste.isTrusted
    @State private var ignoredApps = Clipboard.ignoredApps
    @AppStorage(Clipboard.savePasswordsKey) private var savePasswords = true
    @AppStorage(Clipboard.limitKey) private var historyLimit = 200
    private let updates = UpdateChecker.shared

    var body: some View {
        Form {
            Section {
                Toggle(L(.launchAtLogin), isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, on in
                        try? on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
                        launchAtLogin = SMAppService.mainApp.status == .enabled
                    }
                LabeledContent {
                    ShortcutRecorder(json: $shortcutJSON)
                } label: {
                    HStack(spacing: 6) { Text(L(.showHide)); InfoButton(text: L(.shortcutHint)) }
                }
                Toggle(isOn: $autoPaste) {
                    HStack(spacing: 6) { Text(L(.autoPaste)); InfoButton(text: L(.autoPasteHint)) }
                }
                    .onChange(of: autoPaste) { _, on in if on && !AutoPaste.isTrusted { AutoPaste.requestPermission() } }
                if autoPaste && !pasteAllowed {
                    LabeledContent {
                        Button(L(.openAccessibility)) { NSWorkspace.shared.open(AutoPaste.settings) }
                    } label: {
                        Label(L(.accessibilityOff), systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }
            }

            Section {
                Toggle(isOn: Binding(get: { clipboard.isRecording }, set: { clipboard.isRecording = $0 })) {
                    HStack(spacing: 6) {
                        Text(L(.recordCopies))
                        InfoButton(text: [L(.recordHint), L(.ignoredHint), L(.historyHint, historyLimit),
                                          L(.pinnedHint), L(.passwordsHint)].joined(separator: "\n\n"))
                    }
                }
                Toggle(L(.savePasswords), isOn: $savePasswords)
                if clipboard.accessBlocked {
                    LabeledContent {
                        Button(L(.openPrivacy)) { NSWorkspace.shared.open(Clipboard.privacySettings) }
                    } label: {
                        Label(L(.accessBlocked), systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }
                LabeledContent(L(.ignoredApps)) {
                    HStack(spacing: 6) {
                        if ignoredApps.isEmpty { Text(L(.noApps)).foregroundStyle(.secondary) }
                        ForEach(ignoredApps, id: \.self) { id in
                            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) {
                                Image(nsImage: NSWorkspace.shared.icon(forFile: url.path))
                                    .resizable()
                                    .frame(width: 20, height: 20)
                                    .help(Self.appName(id))
                            }
                        }
                        Menu(L(.edit)) {
                            ForEach(ignoredApps, id: \.self) { id in
                                Button(L(.removeApp, Self.appName(id))) { ignoredApps.removeAll { $0 == id } }
                            }
                            if !ignoredApps.isEmpty { Divider() }
                            Button(L(.addApp)) { addIgnoredApp() }
                        }
                        .fixedSize()
                    }
                }
                Picker(L(.keepUpTo), selection: $historyLimit) {
                    ForEach(Clipboard.limitChoices, id: \.self) { Text($0, format: .number).tag($0) }
                }
                .onChange(of: historyLimit) { _, _ in clipboard.applyLimit() }
                LabeledContent(L(.itemCount, clipboard.items.count)) {
                    Button(L(.clearHistory)) { clipboard.clear() }
                        .disabled(!clipboard.items.contains { !$0.isPinned })
                }
            } header: {
                Text(L(.history))
            }

            Section {
                Toggle(L(.updateAuto), isOn: $updateAuto)
                    .onChange(of: updateAuto) { _, on in if on { Task { await updates.check() } } }
                LabeledContent {
                    switch updates.state {
                    case .available:
                        Button(L(.updateInstall)) { Task { await updates.install() } }
                    default:
                        Button(L(.updateCheck)) { Task { await updates.check() } }
                            .disabled(updates.state == .checking || updates.state == .installing)
                    }
                } label: {
                    // Version always shows; the last check's result goes under it.
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L(.versionLabel) + " " + Self.versionText).textSelection(.enabled)
                        if updates.state != .idle {
                            Text(updateStatus).font(.callout).foregroundStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text(L(.updates))
            } footer: {
                footer(L(.updateNote))
            }

            Section(L(.appearance)) {
                Picker(L(.theme), selection: $theme) {
                    ForEach(ThemeChoice.allCases) { choice in
                        Label(L(choice.title), systemImage: choice.symbol).tag(choice.rawValue)
                    }
                }
                .pickerStyle(.inline)

                Picker(L(.accent), selection: $accent) {
                    ForEach(AccentChoice.allCases) { choice in
                        Label {
                            Text(L(choice.title))
                        } icon: {
                            Image(systemName: "circle.fill").foregroundStyle(choice.color ?? .accentColor)
                        }
                        .tag(choice.rawValue)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
        .padding(EdgeInsets(top: 8, leading: 20, bottom: 20, trailing: 20))
        .frame(width: 500)
        .fixedSize(horizontal: false, vertical: true)  // no scrolling: the window is as tall as the form
        .navigationTitle(L(.settingsTitle))
        .onChange(of: ignoredApps) { _, apps in Clipboard.ignoredApps = apps }
        // Coming back from System Settings activates CoPi: pick up a permission granted there.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            pasteAllowed = AutoPaste.isTrusted
        }
        .onAppear { pasteAllowed = AutoPaste.isTrusted }
    }

    private static func appName(_ bundleID: String) -> String {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return bundleID }
        return FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
    }

    private func addIgnoredApp() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        guard panel.runModal() == .OK, let url = panel.url,
              let id = Bundle(url: url)?.bundleIdentifier, !ignoredApps.contains(id) else { return }
        ignoredApps.append(id)
    }

    private var updateStatus: String {
        switch updates.state {
        case .idle: ""
        case .checking: L(.updateChecking)
        case .upToDate: L(.upToDate)
        case .available(let version, _, _): L(.updateAvailable, version)
        case .installing: L(.updateInstalling)
        case .failed: L(.updateFailed)
        }
    }

    /// Section notes: leading-aligned and secondary, as in SoundPath's Settings.
    private func footer(_ text: String) -> some View {
        Text(text)
            .font(.callout)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private static var versionText: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "?") (\(info?["CFBundleVersion"] as? String ?? "?"))"
    }
}

/// ⓘ next to a setting; its explanation opens in a popover instead of a section footer.
private struct InfoButton: View {
    let text: String
    @State private var shown = false

    var body: some View {
        Button { shown.toggle() } label: { Image(systemName: "info.circle") }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .popover(isPresented: $shown, arrowEdge: .bottom) {
                Text(text)
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: 280, alignment: .leading)
                    .padding(14)
            }
    }
}

struct AboutView: View {
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    var body: some View {
        VStack(spacing: 8) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 96, height: 96)
            Text("CoPi")
                .font(.title2.bold())
            Text(L(.version, version))
                .font(.callout)
                .foregroundStyle(.secondary)
            Text(L(.aboutBody))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
        .padding(28)
        .frame(width: 320)
        .navigationTitle(L(.about))
    }
}
