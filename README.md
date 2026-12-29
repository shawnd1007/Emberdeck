# Emberdeck

An independent player for Apple TV and iPhone. Emberdeck combines two native Nuvio apps with the service directory, genre browsing and setup choices from Lantern. Development builds use local profiles. They do not require or offer Nuvio sign-in.

| Task | Apple TV | iPhone |
| --- | --- | --- |
| Find a movie or show | Search | Search |
| Browse a genre | Sidebar → Genres | Browse → Genres |
| Open a service | Sidebar → Streaming Services | Browse → Streaming Services |
| Pin services | Choose my services → Done → My Services | Same |
| Connect sources | Add-ons → Quick Setup | Browse → Add-ons → Quick Setup |
| Manage add-ons | Add-ons | Browse → Add-ons → Installed |
| Revisit saved titles | Library | Library |

### How browsing works

The shared directory has 37 built-in services and 22 genres. Select a service to see popular movies and shows, search within it, change the decade or sort by newest. Availability depends on region. The regional lookup uses JustWatch. Cinemeta and a provider-specific catalog supply fallbacks. Catalog metadata alone does not grant access to video. Select a title to enter the platform's own detail page, library actions and source picker.

### Local profiles and sources

Each installation has independent profiles, saved lists, viewing history and credentials. There is no Emberdeck sync service. Account-dependent Watch Party is unavailable. Optional services have their own authentication. Changing or removing the local app does not revoke a third-party credential.

* Real-Debrid needs a premium API key. Connecting sends it to Real-Debrid, Torrentio and hosted AIOStreams. One submission registers AIOMetadata, Cinemeta and the verified Torrentio RD and AIOStreams providers in Installed. This is Lantern’s Apple TV Quick Setup preset. A provider that fails verification can be retried with the saved key.
* Usenet needs a Newshosting login and DrunkenSlug API key. It checks the news server and indexer before adding Usenet, AIOMetadata and Cinemeta to Installed. The combined option can connect one provider even when the other fails.
* AIOMetadata uses an independent, English-language configuration hosted by ElfHosted. It includes movie and series catalogs and receives no Debrid or Usenet keys. The app validates its catalog and metadata resources before installing it. Cinemeta stays available if the service is down. Removing the add-on locally leaves the hosted configuration intact.
* Quick Setup uses device-only Keychain entries scoped to a profile. Never put personal keys, provisioning profiles or signing certificates in Git. Manual add-ons retain their upstream configuration behavior.

For an existing setup, open Add-ons to load the saved providers. Use the installed list to disable, move or remove one add-on. Disconnecting a preset in Quick Setup removes its playback add-ons but keeps Cinemeta and manually installed add-ons. A disabled add-on stays disabled after relaunch.

### Playback and stream info

Play defaults to the highest available resolution. On iPhone, choose Best quality, select manually, keep provider order, or set a custom rule in playback settings. Apple TV uses Auto Select Stream with Quality sorting. Hold Play on details to pick a source manually. Automatic playback filters removal notices and tries alternate candidates after startup failures. A source can still fail after playback has started. An indexer can count an attempted Usenet grab toward its quota.

Open Stream Info in the iPhone player or Info on Apple TV to see video and audio details, buffer, dropped frames and display information. Available measurements depend on the playback engine and hardware. The iPhone updates its measurements once per second while the panel is open.

### Development

Use a Mac with Xcode, JDK 17 and the Tuist version in `mise.toml`. The Kotlin/Native dependency build can take a while on a fresh machine. Local development used Xcode 27.2.

**iPhone**

```sh
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
./Scripts/prepare-ios.sh
xcodebuild -project Mobile/iosApp/iosApp.xcodeproj -scheme iosApp \
  -configuration Debug -destination 'generic/platform=iOS Simulator' build
```

The script verifies the SHA-256 of NuvioEngine 0.1.6 before extraction. The full mobile configuration is the default. Device builds require an Apple development team for both the app and Downloads widget. The iOS bundle is `com.shawndelegal.emberdeck`.

**Apple TV simulator**

```sh
tuist generate --no-open --path tvosApp
xcodebuild -workspace tvosApp/NuvioTV.xcworkspace -scheme NuvioTV \
  -configuration Debug -destination 'generic/platform=tvOS Simulator' \
  CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- build
```

Use simulator signing for Quick Setup tests so the simulator can access Keychain. The upstream workspace and scheme names are retained. The tvOS bundle is `com.shawndelegal.emberdeck.tv`. For simulator launches only, `SIMCTL_CHILD_EMBERDECK_TAB` can be set to `genres`, `services` or `addons` before launching via simctl.

**Checks**

Run `Scripts/test-shared.sh` for local validation and provider fixtures. Pass `--live` to check public catalogs, including a scoped search. No account credentials are used. Region and provider availability can affect the live checks. Before release, check live credentials with an authorized account, test playback and seeking on supported media, switch profiles and verify saved state after relaunch.

### Source and license

* Apple TV derives from [bobsupra/NuvioTVOS](https://github.com/bobsupra/NuvioTVOS/tree/2c41e4f4781ef5fdf384c87d43df97db43f16098), tvos-beta-3.6.1.
* The iPhone project in `Mobile` derives from [NuvioMedia/NuvioMobile](https://github.com/NuvioMedia/NuvioMobile/tree/3cfc311b494f25213f5b95a3afdfa619b83ceb50), version 1.0.1, with [MPVKit](https://github.com/NuvioMedia/MPVKit/tree/da4b7da256a5d67dee74f576762ceb9067fc7a71) and [NuvioEngine](https://github.com/NuvioMedia/nuvio-engine/releases/tag/v0.1.6).
* `Shared` contains the Swift catalog, setup and transport code adapted from Lantern. Player integration stays in each platform project. Emberdeck changes the branding, profile entry, navigation and source discovery. It is independent of the upstream projects.

See [GPL-3.0](LICENSE), [Mobile license](Mobile/LICENSE) and bundled third-party notices. Preserve credit and license files when distributing builds.
