import SwiftUI

struct SetupView: View {
    let profile: String
    var onChange: () -> Void = {}
    @State private var choice = "Real-Debrid"
    @State private var key = ""
    @State private var account = NewsAccount()
    @State private var status = ""
    @State private var busy = false
    @State private var hasDebrid = false
    @State private var hasNews = false
    @State private var confirming = false
    @State private var operation: Task<Void, Never>?

    var body: some View {
        Form {
            Section {
                Picker("Connection", selection: $choice) {
                    ForEach(["Real-Debrid", "Usenet", "Both"], id: \.self) { Text($0) }
                }
                if choice != "Usenet" {
                    SecureField("Real-Debrid API key", text: $key)
                    Text("Connecting shares the key with Real-Debrid, Torrentio and hosted AIOStreams to configure your sources.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                if choice != "Real-Debrid" {
                    TextField("Newshosting username", text: $account.user)
                    SecureField("Newshosting password", text: $account.password)
                    SecureField("DrunkenSlug API key", text: $account.apiKey)
                }
                Button {
                    busy = true
                    status = "Testing connection…"
                    operation = Task { await connect() }
                } label: {
                    Label("Connect and configure", systemImage: "bolt.fill")
                }
                if !status.isEmpty { Text(status).font(.callout) }
            } header: {
                #if os(tvOS)
                Text("Quick Setup")
                #else
                Text("Sources for this profile")
                #endif
            } footer: {
                Text("Keys are stored in this device’s Keychain. You can disconnect a source here at any time.")
            }
            if hasDebrid || hasNews {
                Section("On this device") {
                    if hasDebrid { Label("Real-Debrid", systemImage: "checkmark.circle.fill") }
                    if hasNews { Label("Newshosting + DrunkenSlug", systemImage: "checkmark.circle.fill") }
                    Button("Disconnect preset…", role: .destructive) { confirming = true }
                        .confirmationDialog("Remove saved credentials?", isPresented: $confirming) {
                            if hasDebrid { Button("Disconnect Real-Debrid", role: .destructive) { remove(true) } }
                            if hasNews { Button("Disconnect Usenet", role: .destructive) { remove(false) } }
                        }
                }
            }
        }
        .textInputAutocapitalization(.never).autocorrectionDisabled()
        .disabled(busy)
        .onAppear(perform: refresh)
        .onChange(of: choice) { _, _ in status = "" }
        .onDisappear { operation?.cancel() }
        .navigationTitle("Quick Setup")
    }

    private func refresh() {
        hasDebrid = (try? QuickSetup.read(profile)) != nil
        hasNews = (try? NewsAccount.read(profile)) != nil
    }

    private func remove(_ debrid: Bool) {
        do {
            if debrid { try QuickSetup.save(nil, profile) }
            else { try NewsAccount.save(nil, profile) }
            status = "Disconnected"
            refresh()
            onChange()
        } catch { status = "Couldn’t remove credentials. Please try again." }
    }

    @MainActor private func connect() async {
        defer { busy = false }
        var result = [String]()
        do {
            if choice != "Real-Debrid" { try account.validate() }
            if choice != "Usenet" {
                _ = try QuickSetup.validatedKey(key)
                let previous = try QuickSetup.read(profile)
                let setup = try await QuickSetup.configure(key, consent: true, previous: previous, request: QuickSetup.send)
                try Task.checkCancellation()
                guard !setup.ready.isEmpty else { throw QuickSetup.SetupError.offline }
                var config = setup.config
                config.installed = setup.ready
                try QuickSetup.save(config, profile)
                key = ""
                result.append("Connected " + setup.ready.map { $0 == QuickSetup.aio ? "AIOStreams" : "Torrentio" }.joined(separator: " and "))
                if setup.ready.count < QuickSetup.aliases.count { result.append("One provider was unavailable") }
                refresh()
                onChange()
            }
            if choice != "Real-Debrid" {
                try await account.check()
                try Task.checkCancellation()
                try NewsAccount.save(account, profile)
                account = NewsAccount()
                result.append("Usenet connected")
                refresh()
                onChange()
            }
        } catch let error as QuickSetup.SetupError { result.append(error.rawValue) }
        catch let error as NewsError { result.append(error.rawValue) }
        catch is CancellationError { return }
        catch { result.append("Couldn’t save this connection. Please try again.") }
        status = result.joined(separator: " · ")
    }
}

enum ManagedSource: String, CaseIterable {
    case torrent = "Torrentio RD"
    case library = "AIOStreams"
    case news = "Usenet"

    var alias: String {
        switch self {
        case .torrent: return QuickSetup.torrent
        case .library: return QuickSetup.aio
        case .news: return NewsAccount.alias
        }
    }

    static func enabled(for profile: String) -> [Self] {
        let installed = (try? QuickSetup.read(profile))?.installed ?? []
        let news = (try? NewsAccount.read(profile)) != nil
        return allCases.filter { $0 == .news ? news : installed.contains($0.alias) }
    }

    func streams(type: String, video: String, profile: String) async -> [Object] {
        if self == .news { return await NewsAccount.search(video, profile: profile).0 }
        guard let config = try? QuickSetup.read(profile) else { return [] }
        let addon = Addon(url: alias, manifest: [:], managed: config)
        return await addon.request("stream", type, video).rows("streams")
    }
}
