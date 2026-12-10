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
    @AppStorage(Clipboard.soundsKey) private var sounds = true
    @AppStorage(Clipboard.copySoundKey) private var copySound = "Tink"
    @AppStorage(Clipboard.pasteSoundKey) private var pasteSound = "Pop"
    @AppStorage(ThemeChoice.defaultsKey) private var theme = ThemeChoice.system.rawValue
    @AppStorage(AccentChoice.defaultsKey) private var accent = AccentChoice.system.rawValue
    private let updates = UpdateChecker.shared

    var body: some View {
        Form {
            Section {
                Toggle(L(.launchAtLogin), isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, on in
                        try? on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
                        launchAtLogin = SMAppService.mainApp.status == .enabled
                    }
            }

            Section {
                LabeledContent(L(.versionLabel)) {
                    Text(Self.versionText).foregroundStyle(.secondary).textSelection(.enabled)
                }
                LabeledContent(L(.built)) {
                    Group {
                        if let date = Self.buildDate {
                            Text(date, format: Date.FormatStyle(date: .abbreviated, time: .standard))
                        } else {
                            Text(verbatim: "?")
                        }
                    }
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                }
            }

            Section {
                LabeledContent(L(.showHide)) { ShortcutRecorder(json: $shortcutJSON) }
            } header: {
                Text(L(.globalShortcut))
            } footer: {
                footer(L(.shortcutHint))
            }

            Section {
                Toggle(L(.recordCopies), isOn: Binding(get: { clipboard.isRecording },
                                                      set: { clipboard.isRecording = $0 }))
                Toggle(L(.playSounds), isOn: $sounds)
                if sounds {
                    soundPicker(L(.copySound), selection: $copySound)
                    soundPicker(L(.pasteSound), selection: $pasteSound)
                }
                if clipboard.accessBlocked {
                    LabeledContent {
                        Button(L(.openPrivacy)) { NSWorkspace.shared.open(Clipboard.privacySettings) }
                    } label: {
                        Label(L(.accessBlocked), systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }
            } header: {
                Text(L(.history))
            } footer: {
                footer(L(.recordHint))
            }

            Section {
                LabeledContent(L(.itemCount, clipboard.items.count)) {
                    Button(L(.clearHistory)) { clipboard.clear() }
                        .disabled(clipboard.items.isEmpty)
                }
            } footer: {
                footer(L(.historyHint, Clipboard.limit))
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
                    Text(updateStatus).foregroundStyle(.secondary)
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
    }

    private var updateStatus: String {
        switch updates.state {
        case .idle: L(.versionLabel) + " " + UpdateChecker.currentVersion
        case .checking: L(.updateChecking)
        case .upToDate: L(.upToDate)
        case .available(let version, _, _): L(.updateAvailable, version)
        case .installing: L(.updateInstalling)
        case .failed: L(.updateFailed)
        }
    }

    /// Picking a sound plays it; the button next to the menu plays it again.
    private func soundPicker(_ title: String, selection: Binding<String>) -> some View {
        LabeledContent(title) {
            HStack(spacing: 6) {
                Picker(title, selection: selection) {
                    ForEach(Clipboard.soundNames, id: \.self) { Text(verbatim: $0).tag($0) }
                }
                .labelsHidden()
                .fixedSize()
                .onChange(of: selection.wrappedValue) { _, name in Clipboard.preview(name) }
                Button { Clipboard.preview(selection.wrappedValue) } label: {
                    Image(systemName: "play.fill")
                }
                .buttonStyle(.borderless)
                .help(L(.playSound))
            }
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

    /// When this binary was linked: tells a fresh build from an old one at a glance.
    private static var buildDate: Date? {
        Bundle.main.executableURL.flatMap {
            (try? $0.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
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
