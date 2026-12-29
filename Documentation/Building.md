# Build Emberdeck

[Back to Emberdeck](../README.md) · [Set up providers](Setup.md)

Use a Mac with Xcode and the simulator runtime for the app you want to build. Development used Xcode 27.2. The iPhone app targets iOS 17 and later. The Apple TV app targets tvOS 18 and later.

```sh
git clone https://github.com/shawnd1007/Emberdeck.git
cd Emberdeck
```

Run the commands below from the repository root. The Xcode projects retain the upstream scheme names. The installed apps are called Emberdeck.

## iPhone

Install JDK 17. The first build downloads Gradle and Kotlin/Native dependencies and can take several minutes.

```sh
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
export NUVIO_IOS_DISTRIBUTION=full
./Scripts/prepare-ios.sh
xcodebuild -project Mobile/iosApp/iosApp.xcodeproj -scheme iosApp \
  -configuration Debug -destination 'generic/platform=iOS Simulator' build
```

[prepare-ios.sh](../Scripts/prepare-ios.sh) downloads NuvioEngine 0.1.6 and verifies the archive’s SHA-256 checksum before extracting it. The full configuration is the default.

To run the app, open `Mobile/iosApp/iosApp.xcodeproj`, select **iosApp**, and choose an iPhone simulator. For a physical iPhone, select your Apple development team for the app and Downloads widget. Use bundle identifiers registered to your team. The checked-in app identifier is `com.shawndelegal.emberdeck`.

## Apple TV

Install Tuist 4.207.0, the version pinned in [mise.toml](../mise.toml). Tuist generates the workspace from [Project.swift](../tvosApp/Project.swift).

```sh
tuist generate --no-open --path tvosApp
xcodebuild -workspace tvosApp/NuvioTV.xcworkspace -scheme NuvioTV \
  -configuration Debug -destination 'generic/platform=tvOS Simulator' \
  CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- build
```

Open `tvosApp/NuvioTV.xcworkspace`, select **NuvioTV**, and choose an Apple TV simulator. Keep simulator signing enabled so Quick Setup can use Keychain.

For a physical Apple TV, copy [Signing.local.example.xcconfig](../tvosApp/Configurations/Signing.local.example.xcconfig) to `tvosApp/Configurations/Signing.local.xcconfig` and set `DEVELOPMENT_TEAM`. Use your own bundle identifiers for the app and Top Shelf extension. The checked-in app identifier is `com.shawndelegal.emberdeck.tv`.

Personalized Top Shelf previews need a shared App Group in both targets’ entitlements and provisioning profiles. If you build without the App Group, omit the entitlement in both targets for that build. The main app can still run without personalized previews.

Keep signing certificates, provisioning profiles, local configuration, and service credentials out of Git.

## Checks

```sh
./Scripts/test-shared.sh
./Scripts/test-shared.sh --live
```

The first command runs local catalog, metadata, and provider checks. The second also queries public catalogs and tries a search within a service. It uses no account credentials. Results vary with region and provider availability.

For a simulator launch through `simctl`, set `SIMCTL_CHILD_EMBERDECK_TAB` to `genres`, `services`, or `addons` to open that section directly on tvOS.

Before distributing a build, verify setup with an authorized test account, play and seek through supported media, switch profiles, and confirm that saved state survives a relaunch.

## Source versions and notices

- **Apple TV** · [NuvioTVOS tvos-beta-3.6.1](https://github.com/bobsupra/NuvioTVOS/tree/2c41e4f4781ef5fdf384c87d43df97db43f16098) with [vendored playback dependencies](../Vendor/README.md).
- **iPhone** · [NuvioMobile 1.0.1](https://github.com/NuvioMedia/NuvioMobile/tree/3cfc311b494f25213f5b95a3afdfa619b83ceb50), [MPVKit](https://github.com/NuvioMedia/MPVKit/tree/da4b7da256a5d67dee74f576762ceb9067fc7a71), and [NuvioEngine 0.1.6](https://github.com/NuvioMedia/nuvio-engine/releases/tag/v0.1.6).
- **Emberdeck** · [Shared](../Shared) contains Swift catalog, setup, and networking code adapted from Lantern. Emberdeck changes the branding, local profile entry, navigation, source discovery, automatic playback, and player information. Each platform retains its own player integration.

See the [project license](../LICENSE), [mobile license](../Mobile/LICENSE), [MPVKit license](../MPVKit/LICENSE), [AetherEngine license](../Vendor/AetherEngine/LICENSE), [FFmpeg notices](../Vendor/FFmpegBuild/LICENSES), [NuvioEngine notices](../nuvio-engine/platform/apple/nuvio-engine-apple-0.1.6/THIRD_PARTY_NOTICES.md), [IPTV notices](../ThirdParty), and [audio licenses](../tvosApp/NuvioTV/Resources/AudioLicenses). Retain upstream credits and the applicable notices when sharing builds.
