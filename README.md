<p align="center">
  <img src="Documentation/Emberdeck.png" width="88" alt="">
</p>
<h1 align="center">Emberdeck</h1>
<p align="center">
  <strong>A personal media player for Apple TV and iPhone.</strong><br>
  Browse by streaming service or genre. Press Play to start the best available match from your sources.
</p>
<p align="center">
  <a href="#on-iphone">iPhone</a> ·
  <a href="#on-apple-tv">Apple TV</a> ·
  <a href="Documentation/Setup.md">Quick Setup</a> ·
  <a href="Documentation/Building.md">Build from source</a> ·
  <a href="#credits-and-license">Credits</a>
</p>

![Emberdeck on Apple TV, with a featured film above rows of popular movies and series](Documentation/Screenshots/tv-home.jpg)

## On iPhone

Start with a title on **Home**, or open **Browse** to explore **22 genres** and **37 streaming services**. Pick a service to see its popular movies and TV shows in separate rows. Search within the catalog, filter by decade, or sort by newest.

<p align="center">
  <a href="Documentation/Screenshots/iphone-home.jpg"><img src="Documentation/Screenshots/iphone-home.jpg" width="31%" alt="iPhone Home featuring Dune and popular movies"></a>
  <a href="Documentation/Screenshots/iphone-genres.jpg"><img src="Documentation/Screenshots/iphone-genres.jpg" width="31%" alt="Genres on iPhone, from Action through Romance"></a>
  <a href="Documentation/Screenshots/iphone-service.jpg"><img src="Documentation/Screenshots/iphone-service.jpg" width="31%" alt="The Netflix catalog on iPhone with separate movie and TV rows"></a>
</p>

## On Apple TV

Open **Streaming Services** or **Genres** directly from the sidebar. Choose **My Services** to narrow the directory to your favorites. Add a title to your watchlist for later or return to a saved title in **Library**.

<p align="center">
  <a href="Documentation/Screenshots/tv-services.png"><img src="Documentation/Screenshots/tv-services.png" width="49%" alt="The searchable Apple TV service directory with My Services and Choose my services"></a>
  <a href="Documentation/Screenshots/tv-genres.png"><img src="Documentation/Screenshots/tv-genres.png" width="49%" alt="A searchable grid of genre tiles on Apple TV"></a>
</p>

## From browsing to playback

- **Connect once per profile.** In **Add-ons → Quick Setup**, choose Real-Debrid, Usenet, or both. Emberdeck checks the connection and adds the configured providers to **Installed**. You can also add a manifest manually.
- **Press Play.** Emberdeck tries the highest available resolution first, skips known removal notices, and tries another source if playback fails to start. To choose a source on Apple TV, focus **Play** and hold **Select**.
- **See what’s playing.** Open **Stream Info** on iPhone or **Info** on Apple TV for codec, resolution, frame rate, audio, buffer, and dropped frames. The available stats depend on the player and hardware.

[See the setup screens and learn how credentials are handled →](Documentation/Setup.md)

## Get started

Emberdeck is available as source code. [Build the apps with Xcode](Documentation/Building.md) for **iOS 17+** or **tvOS 18+**.

Each device has its own profiles, library, watchlist, and history. No Emberdeck or Nuvio account is required. Third-party services may require their own accounts. Catalog availability varies by region. Emberdeck includes no subscriptions or video content. Use sources you have permission to access.

## Credits and license

Emberdeck is an independent project built on [NuvioTVOS](https://github.com/bobsupra/NuvioTVOS/tree/2c41e4f4781ef5fdf384c87d43df97db43f16098) and [NuvioMobile](https://github.com/NuvioMedia/NuvioMobile/tree/3cfc311b494f25213f5b95a3afdfa619b83ceb50). It brings Lantern’s service directory, genre browsing, Quick Setup, and playback choices to both apps. Thanks to the upstream developers and contributors.

[GPL-3.0](LICENSE) · [Mobile license](Mobile/LICENSE) · [Source versions and third-party notices](Documentation/Building.md#source-versions-and-notices)
