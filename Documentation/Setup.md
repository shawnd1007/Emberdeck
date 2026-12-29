# Set up Emberdeck

[Back to Emberdeck](../README.md) · [Build the apps](Building.md)

Start with the local profile on each device. You can browse before connecting a playback source. Every profile has its own saved titles, history, and add-ons.

| What you want to do | Apple TV | iPhone |
| --- | --- | --- |
| Look up a title | Search | Search |
| Browse a genre | Sidebar → Genres | Browse → Genres |
| See one service’s catalog | Sidebar → Streaming Services | Browse → Streaming Services |
| Save favorite services | Choose my services → Done → My Services | Choose my services → Done → My Services |
| Connect providers | Add-ons → Quick Setup | Browse → Add-ons → Quick Setup |
| Review installed add-ons | Add-ons | Browse → Add-ons → Installed |
| Find saved titles | Library | Library |

## Quick Setup

1. Open **Quick Setup** in the profile that will use the connection.
2. Choose **Real-Debrid**, **Usenet**, or **Both**. Review which services receive your credentials below.
3. Enter the requested details and select **Connect and install add-ons**.
4. Return to **Add-ons** and check which providers are active. With both connections working, you should see AIOMetadata, Cinemeta, Torrentio RD, AIOStreams, and Usenet.

<p align="center">
  <a href="Screenshots/iphone-setup.png"><img src="Screenshots/iphone-setup.png" width="20%" alt="Quick Setup on iPhone with an empty Real-Debrid API key field"></a>
  <a href="Screenshots/tv-addons.png"><img src="Screenshots/tv-addons.png" width="77%" alt="Apple TV Add-ons showing the Real-Debrid preset with AIOMetadata, Cinemeta, Torrentio RD, and AIOStreams active"></a>
</p>

### What each service receives

| Choice | What you provide | How Emberdeck uses it |
| --- | --- | --- |
| Real-Debrid | API key for a premium account | Sends the key to Real-Debrid to check the account, Torrentio to configure streams, and AIOStreams hosted by ElfHosted to configure the Debrid library. |
| Usenet | Newshosting username and password, plus a DrunkenSlug API key | Logs in to Newshosting over TLS and sends the indexer key to DrunkenSlug for a test search. |
| Both | Both sets of credentials | Runs both checks. One connection can succeed even if the other fails. |

Quick Setup stores credentials in this device’s Keychain for the selected profile. A third-party service may retain its configuration. Disconnecting a preset removes the local connection and its playback add-ons. To revoke a key, use the service that issued it. Manual add-ons manage their own configuration.

**Metadata.** Quick Setup creates a separate English-language AIOMetadata configuration on ElfHosted without sending Debrid or Usenet credentials to it. Emberdeck checks that the manifest supplies catalogs and metadata. Cinemeta stays available if AIOMetadata is down. Removing the local add-on leaves the hosted configuration intact.

**Catalogs.** Regional lookups use JustWatch. Cinemeta and service-specific catalogs provide fallback results. A listing tells you about a title. Playback requires a working source that you’re authorized to use.

## Playback controls

**Apple TV.** With **Auto Select Stream** and **Quality** sorting, select **Play** for automatic playback. Hold **Select** on the Play button to choose a source yourself.

**iPhone.** Playback settings let you use **Best quality**, choose manually, follow provider order, or set a custom rule. During playback, open **Stream Info** to see live measurements. The panel updates once per second while open.

Automatic selection can retry a failed startup. Playback can still fail after the video starts. An attempted Usenet download can count toward the indexer’s quota.

## If something is missing

- **Connected but missing from Installed.** Reopen **Add-ons** in the same profile so Emberdeck can load the saved providers. In **Quick Setup**, choose **Real-Debrid** to retry missing providers with the saved key.
- **An add-on is disabled.** Enable it in the installed list. The choice persists across launches. You can also reorder or remove add-ons here.
- **A different device has an empty library.** Profiles and saved lists stay on each device. Emberdeck has no cross-device sync service. Account-dependent Watch Party is unavailable.

Keep keys, passwords, and configured manifest URLs out of public bug reports and screenshots.
