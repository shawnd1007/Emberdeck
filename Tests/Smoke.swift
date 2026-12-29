import Foundation
import Security

@main enum Smoke {
    static func main() async throws {
        let services = Service.all.filter(\.builtin)
        precondition(Set(services.map(\.id)).count == services.count)
        precondition(Set(Category.all.map(\.name)).count == Category.all.count)
        print("\(services.count) built-in services, \(Category.all.count) genres")

        let sample = "0123456789abcdef"
        let provider: QuickSetup.Request = { url, bearer, payload in
            if bearer != nil { return (200, ["type": "premium", "premium": 1]) }
            if payload != nil {
                return (200, ["success": true, "data": ["uuid": UUID().uuidString, "encryptedPassword": "fixture"]])
            }
            let name = url.contains("torrentio") ? "Torrentio" : "AIOStreams"
            return (200, ["name": name, "id": name.lowercased(), "resources": ["stream"]])
        }
        for consent in [false, true] {
            do {
                _ = try await QuickSetup.configure("bad", consent: consent, previous: nil) { _, _, _ in
                    fatalError("Should not contact a provider")
                }
                fatalError("Invalid input")
            } catch let error as QuickSetup.SetupError {
                precondition(error == (consent ? .invalid : .consent))
            }
        }
        let result = try await QuickSetup.configure(sample, consent: true, previous: nil, request: provider)
        precondition(result.ready == QuickSetup.aliases)
        let partial = try await QuickSetup.configure(sample, consent: true, previous: nil) { url, bearer, payload in
            if url.contains("elfhosted") { return (503, [:]) }
            return await provider(url, bearer, payload)
        }
        precondition(partial.ready == [QuickSetup.torrent])
        precondition(QuickSetup.query("one")[kSecAttrAccount as String] as? String != QuickSetup.query("two")[kSecAttrAccount as String] as? String)
        do {
            _ = try await QuickSetup.configure(sample, consent: true, previous: nil) { _, _, _ in
                (401, [:])
            }
            fatalError("Rejected account accepted")
        } catch QuickSetup.SetupError.rejected {}
        let series = NewsAccount.parameters("tt1234567:2:4")
        precondition(series?["season"] == "2" && series?["ep"] == "4" && series?["t"] == "tvsearch")
        precondition(NewsAccount.parameters("tt1234567")?["t"] == "movie")
        precondition(NewsAccount.parameters("tt1234567:2:x") == nil)
        let feed = """
        <rss><channel><item><title>Fixture</title>
        <enclosure length="100000000" url="https://example.invalid/api?id=fixture_1&amp;apikey=hidden"/>
        </item></channel></rss>
        """
        let items = try NewsXML.parse(Data(feed.utf8), nzb: false).results
        precondition(items.count == 1 && (items[0]["release"] as? NewsRelease)?.id == "fixture_1")
        precondition(!String(describing: items).contains("hidden"))
        let nzb = """
        <nzb><file subject="fixture"><segments>
        <segment number="1" bytes="1536">part1@example.invalid</segment>
        <segment number="2" bytes="1024">part2@example.invalid</segment>
        </segments></file></nzb>
        """
        let files = try NewsXML.parse(Data(nzb.utf8), nzb: true).files
        precondition(files.first?.segments.count == 2)
        let broken = nzb.replacingOccurrences(of: "number=\"2\"", with: "number=\"3\"")
        let invalid = try NewsXML.parse(Data(broken.utf8), nzb: true).files
        precondition(invalid.isEmpty)
        print("Real-Debrid and Usenet fixtures passed")
        guard CommandLine.arguments.contains("--live") else { return }
        for query in [
            Selection(type: "movie", services: ["nfx"]),
            Selection(type: "series", services: ["nfx"]),
            Selection(type: "movie", services: ["dnp"]),
            Selection(type: "movie", category: Category.all.first),
            Selection(type: "series", services: ["nfx"], term: "Stranger Things")
        ] {
            let page = await query.fetch(0, refs: [])
            let items = page?.items ?? []
            print(query.services, query.type, query.term, items.count, items.first?.name ?? "—")
            guard !items.isEmpty, items.allSatisfy({ $0.type == query.type }) else { throw URLError(.badServerResponse) }
        }
    }
}
