# YouTube to MP3

A tiny desktop app: paste a YouTube link, press **Download MP3**, and the song is saved to your **Downloads** folder.

Works on **Windows** and **Mac**. It installs everything it needs by itself (including Python on Windows, if it's missing or too old) and keeps itself up to date.

## Install

### Windows

1. Press the **Windows key**, type `powershell` and press **Enter**.
2. Paste this line and press **Enter**:

   ```powershell
   irm https://raw.githubusercontent.com/vasiloudisG/youtube-to-mp3/main/install.ps1 | iex
   ```

3. Wait until it says **All done!** (a few minutes the first time), then press any key.

A red **YouTube to MP3** icon appears on the desktop and in the Start menu.

**Or from cmd** (if PowerShell shows `>>` and does nothing): press the **Windows key**, type `cmd`, press **Enter**, then paste:

```bat
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/vasiloudisG/youtube-to-mp3/main/install.ps1 | iex"
```

### Mac

Open **Terminal**, paste this line and press **Enter**:

```bash
curl -fsSL https://raw.githubusercontent.com/vasiloudisG/youtube-to-mp3/main/install.sh | bash
```

**YouTube to MP3** appears in your Applications folder.

### With git (optional)

If git is installed, you can clone the repo and run the installer instead:

```
git clone https://github.com/vasiloudisG/youtube-to-mp3
```

Then double-click `install-windows.bat` (Windows) or `install-mac.command` (Mac) in the `youtube-to-mp3` folder.

## Use

1. Copy a link from YouTube.
2. Open **YouTube to MP3**, press **Paste**, then **Download MP3**.
3. When the bar turns green, the song is in **Downloads**. **Show in folder** takes you straight to it.

## Update

The app updates its downloader by itself every time you close it. To get a new version of the app itself, run the install command again.

## If something goes wrong

The app writes errors to `youtube_mp3.log`:

- Windows: `%LOCALAPPDATA%\YouTube to MP3\youtube_mp3.log`
- Mac: `~/Library/Application Support/YouTube to MP3/youtube_mp3.log`

## How it works

A small Python app ([CustomTkinter](https://github.com/TomSchimansky/CustomTkinter) for the window) using [yt-dlp](https://github.com/yt-dlp/yt-dlp) to download and a bundled ffmpeg to convert to MP3.

For personal use only. Only download music you have the right to.
