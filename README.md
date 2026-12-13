# Lanowatch

**Watch a movie with friends from different homes.** One person runs the server. Everyone opens the same address. Play, pause and seeking stay in sync.

![Lanowatch screening room](docs/watch-room.webp)

## Host on Linux

Run these commands as **root** on a Debian/Ubuntu x86-64 VPS with **systemd**. The normal setup obtains HTTPS automatically. Open TCP **80** and **443** on the VPS and provider firewall.

- **Standard:** Use public TCP **443**. For automatic certificate setup, allow inbound **80 and 443**.
- **Your own port:** Append a free port, such as `:8433`, to your public IP address or domain. Open TCP 80 and that port for automatic HTTPS. If port 80 is unavailable, use an existing proxy or provide a trusted certificate and matching private key. Keep the Lanowatch backend private.
- **Existing HTTPS proxy:** Use the [advanced proxy instructions](docs/linux-server.md#custom-https-port-with-an-existing-proxy) instead of running the managed proxy below.

**1. Download the server**

```bash
apt update && apt install -y git curl ca-certificates iproute2 util-linux openssl && git clone --depth 1 --branch main https://github.com/kavianpcx/lanowatch.git "$HOME/lanowatch-managed" && bash "$HOME/lanowatch-managed/scripts/setup-managed-https.sh" --download-only
```

For an existing installation, download updates without stopping the running server:

```bash
git -C "$HOME/lanowatch-managed" pull --ff-only origin main && bash "$HOME/lanowatch-managed/scripts/setup-managed-https.sh" --download-only
```

When the room is empty, stop the old server with **Ctrl+C** before starting the updated version.

**2. Start the server**

```bash
bash "$HOME/lanowatch-managed/scripts/setup-managed-https.sh"
```

1. If the detected public address is correct, press **Enter**. Otherwise enter your public IPv4 or domain. For a custom port, add `:8433` to your address.
2. Choose **1 (Direct)** or **2 (Shared)** when asked. Enter selects Direct. In Direct, anyone who connects can add and control media in the single room. In Shared, each person can create a room or join with its code; the creator is host and can allow or revoke other members' media access and remove them. Share the room code with friends who should join.
3. Keep the terminal open. Copy the complete **`CONNECT URL`** into **Server address** in every client.

For unattended setup, `LANOWATCH_ROOM_MODE=direct` or `LANOWATCH_ROOM_MODE=shared` selects the mode without the prompt.

For a custom port such as **8433**, TCP **80** and **8433** must be open so Caddy can issue a trusted certificate. If TCP 80 cannot be opened, use the [existing HTTPS proxy](docs/linux-server.md#custom-https-port-with-an-existing-proxy) or provide an already trusted certificate as described in the [advanced HTTPS guide](docs/linux-server.md#custom-https-port).

[Custom HTTPS details](docs/linux-server.md#custom-https-port) · [Existing proxies and background service](docs/linux-server.md)

## Join and watch

1. Open a client below, paste the **`CONNECT URL`** into **Server address**, then select **Connect**. Or open the same URL in your browser.
2. **Direct:** No code. In a browser, select **Join watch party**. **Shared:** One person selects **Create room**; others select **Join room** and enter the room code separately.
3. Choose or drop a video, wait for **Video ready**, then press Play. Friends stream the movie without keeping a separate copy. In Shared, only the host and allowed contributors can add videos for the room.

## Install

| Device | Download |
| --- | --- |
| Windows x64 | [Setup EXE](https://github.com/kavianpcx/lanowatch/releases/download/v0.3.0/Lanowatch-Setup-v0.2.1-windows-amd64.exe) · Optional desktop shortcut during setup |
| Linux x86-64 | [Desktop client archive](https://github.com/kavianpcx/lanowatch/releases/download/v0.3.1/lanowatch-client-v0.3.1-linux-amd64.tar.gz) · Extract and run `Lanowatch-linux-x64/Lanowatch` |
| Mac with Apple silicon | [Lanowatch.app preview ZIP](https://github.com/kavianpcx/lanowatch/releases/download/v0.3.0/lanowatch-macos-arm64-preview.zip) · Extract and open the app |
| Android | [Preview APK](https://github.com/kavianpcx/lanowatch/releases/download/v0.2.0/afterglow-client-v0.2.0-android-preview.apk) · Opens as **Afterglow Watch Preview** |
| iPhone, iPad and browser | Open the host’s HTTPS address. No download. |
| Linux VPS (x86-64) | [Server archive](https://github.com/kavianpcx/lanowatch/releases/download/v0.3.5/lanowatch-server-v0.3.5-linux-amd64.tar.gz) · See [Host on Linux](#host-on-linux) |

On **iPhone or iPad**, open the room URL in Safari. To keep it on your Home Screen, use **Share → Add to Home Screen** and enable **Open as Web App** if offered. [Apple’s instructions](https://support.apple.com/guide/iphone/open-as-web-app-iphea86e5236/27/ios/27)

<details>
<summary>Checksums and preview notes</summary>

[Server v0.3.5 release](https://github.com/kavianpcx/lanowatch/releases/tag/v0.3.5) · [Server SHA-256](https://github.com/kavianpcx/lanowatch/releases/download/v0.3.5/LANOWATCH-SHA256SUMS.txt) · [Linux desktop v0.3.1 SHA-256](https://github.com/kavianpcx/lanowatch/releases/download/v0.3.1/LANOWATCH-SHA256SUMS.txt) · [Windows and Mac SHA-256](https://github.com/kavianpcx/lanowatch/releases/download/v0.3.0/LANOWATCH-DESKTOP-SHA256SUMS.txt)

The Windows installer is not Authenticode-signed. The macOS preview is Apple silicon only and is not notarized. The Android preview still uses its original signing identity and opens as **Afterglow Watch Preview**. If your device blocks a preview, use the browser.

</details>

[Playback, links and subtitles](docs/playback.md) · [MIT License](LICENSE) © 2026 Kavian PCX
