# Villoh's Scoop Bucket

Custom [Scoop](https://scoop.sh) bucket for apps by Villoh, plus a few third-party apps that have no manifest elsewhere.

## Usage

```powershell
scoop bucket add villoh https://github.com/Villoh/scoop-bucket
scoop install villoh/tunnel-agent
```

## Apps

| App | Description |
|-----|-------------|
| [tunnel-agent](bucket/tunnel-agent.json) | Desktop UI for CLIProxyAPI and Perplexity WebUI Scraper. Manage OAuth providers, API keys and session accounts, then point any coding agent at the local endpoint |
| [yt-dlp-gui](bucket/yt-dlp-gui.json) | Third-party Tauri GUI for yt-dlp ([imsyy/yt-dlp-gui](https://github.com/imsyy/yt-dlp-gui)): queue, formats, SponsorBlock, subtitles, clip trimming. Installed from the upstream MSI |
| [sheprd](bucket/sheprd.json) | Third-party native desktop app ([sheprd-labs/sheprd](https://github.com/sheprd-labs/sheprd)) for running a team of coding agents; bundles herdr-core. Bumped after a 3-day release cooldown |
| [herdr-app](bucket/herdr-app.json) | Third-party Herdr desktop app ([herdr.dev](https://herdr.dev)). Not on GitHub Releases, so it is bumped by hand (`checkver` / `autoupdate` are in the manifest); the app also updates itself |
