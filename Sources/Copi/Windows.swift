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
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
        .padding(EdgeInsets(top: 8, leading: 20, bottom: 20, trailing: 20))
        .frame(width: 500)
        .fixedSize(horizontal: false, vertical: true)  // no scrolling: the window is as tall as the form
        .navigationTitle(L(.settingsTitle))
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
