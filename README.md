<p align="center">
  <img src="docs/images/logo.png" alt="PrismShare" width="320">
</p>

<h1 align="center">PrismShare™ for Windows</h1>

<p align="center">
  <b>See and control another Windows computer over the internet with a 9-digit ID and a passcode.</b><br>
  Peer-to-peer and end-to-end encrypted. No account, no login, nothing to install.
</p>

<p align="center">
  <a href="PrismShare-Setup-1.0.0.exe"><b>⬇ Download the PrismShare 1.0.0 installer (Windows, 76 MB)</b></a><br>
  <sub>or the <a href="PrismShare-1.0.0.exe">portable exe</a> (72 MB, no installation)</sub>
</p>

---

## Contents

1. [Download](#1-download)
2. [Install and start PrismShare](#2-install-and-start-prismshare)
3. [Share your screen (let someone connect to you)](#3-share-your-screen)
4. [Connect to another computer](#4-connect-to-another-computer)
5. [If it can't connect: connect by IP address](#5-if-it-cant-connect-connect-by-ip-address)
6. [Settings](#6-settings)
7. [Safety and privacy](#7-safety-and-privacy)
8. [Limits](#8-limits)
9. [Updates](#9-updates)
10. [Uninstall](#10-uninstall)
11. [Troubleshooting](#11-troubleshooting)
12. [For maintainers: building the installer and publishing updates](#12-for-maintainers-building-the-installer-and-publishing-updates)

---

## 1. Download

| File | Description |
|---|---|
| [`PrismShare-Setup-1.0.0.exe`](PrismShare-Setup-1.0.0.exe) | **Installer (recommended).** Installs PrismShare with Start menu shortcuts, keeps it up to date, and uninstalls it from Windows Settings |
| [`PrismShare-Setup-1.0.0.exe.sha256`](PrismShare-Setup-1.0.0.exe.sha256) | SHA-256 checksum of the installer |
| [`PrismShare-1.0.0.exe`](PrismShare-1.0.0.exe) | Portable app: a single file that runs without installing (no automatic updates) |
| [`PrismShare-1.0.0.exe.sha256`](PrismShare-1.0.0.exe.sha256) | SHA-256 checksum of the portable app |

**Requirements:** Windows 10 or 11 (64-bit) and an internet connection. You do **not** need admin rights.

**Check the download (optional).** In PowerShell, in the folder where you saved the file:

```powershell
Get-FileHash .\PrismShare-Setup-1.0.0.exe -Algorithm SHA256
```

The hash must match the `.sha256` file:

| File | SHA-256 |
|---|---|
| `PrismShare-Setup-1.0.0.exe` | `28D573918A5A52CAB4A647319111D8BA10A8C7DC832BFE0429C397F0951A2D67` |
| `PrismShare-1.0.0.exe` | `AE3F177B751EA187114F60CCE97536609B2DFD9685FDE291FFDEFA200F896407` |

---

## 2. Install and start PrismShare

### With the installer (recommended)

1. Run `PrismShare-Setup-1.0.0.exe`. You do **not** need admin rights: PrismShare is installed for your Windows user only, in `%LOCALAPPDATA%\Programs\PrismShare`.
2. If Windows shows **"Windows protected your PC"** (SmartScreen), click **More info** and then **Run anyway**. This appears because the installer is not code-signed yet.
3. Choose the options and click **Install**:
   - **Create a desktop shortcut**
   - **Check for PrismShare updates when I sign in to Windows** (see [Updates](#9-updates))
4. Click **Finish** to start PrismShare. Later, start it from the **Start menu → PrismShare**.

### Without installing (portable)

1. Save `PrismShare-1.0.0.exe` anywhere, such as the Desktop, Downloads or a USB stick.
2. Double-click it. If SmartScreen appears, click **More info** and then **Run anyway**.

The portable exe does not update itself: download the new version from this page.

### First start

- Every start takes a few extra seconds while PrismShare unpacks itself.
- When you share your screen for the first time, Windows Firewall may ask about network access. Click **Allow** for **Private networks**.

**Both computers must have PrismShare open at the same time.**

PrismShare opens on the Home screen. Choose what you want to do:

<p align="center"><img src="docs/images/home.png" alt="PrismShare Home screen" width="760"></p>

- **Share my screen**: let someone else view (and, if you allow it, control) **this** computer.
- **Connect to a screen**: view and control **another** computer.

The bar at the bottom shows your network. **Network: Good** means direct connections will probably work.

---

## 3. Share your screen

Do this on the computer that **someone else** will view or control.

1. On the Home screen, click **Share**.
2. PrismShare shows **Your ID** and a **Passcode**:

   <p align="center"><img src="docs/images/share.png" alt="Share my screen: ID and passcode" width="760"></p>

3. Give the ID and passcode to the other person, for example by phone or WhatsApp. **Copy** puts both on the clipboard.
4. When they connect, PrismShare asks you to **Allow** or **Deny**. You decide whether they may only **view** or also **control** the mouse and keyboard. If you do nothing, the request is denied after 30 seconds.
5. While someone is connected, a **red bar** at the top of the screen and a **red border** show that your screen is being viewed.
6. To end the session at any time, click **Disconnect** on the red bar or press **Ctrl + Alt + Shift + X**.

> **Tips**
> - **New passcode** creates a new passcode at once. PrismShare also creates a new one after every session.
> - After 3 wrong passcode attempts, PrismShare changes the passcode and pauses for 60 seconds.
> - **Stop sharing** turns sharing off. Nobody can connect until you click **Share** again.

---

## 4. Connect to another computer

Do this on **your** computer, to view or control the other one.

1. Ask the other person to click **Share** and tell you their **ID** and **Passcode**.
2. On the Home screen, click **Connect**.
3. On the **By ID** tab, type the **Partner ID** and the **Passcode**. Spaces, dashes and lower-case letters are fine.

   <p align="center"><img src="docs/images/connect-id.png" alt="Connect to a screen by ID" width="760"></p>

4. Leave **Request control** ticked to use the mouse and keyboard. Untick it to only watch.
5. Click **Connect** and wait for the other person to click **Allow**.

**In the viewer toolbar:**

| Control | What it does |
|---|---|
| **Fit / 100%** | Fit the remote screen in the window, or show it at full size |
| **Full** | Full screen. The Windows key and Alt + Tab go to the remote computer only in full screen |
| **Quality: Auto / High / Low** | Choose **Low** on a slow connection |
| **Ctrl+Alt+Del** | Windows doesn't let apps send the real Ctrl + Alt + Del (see [Limits](#8-limits)) |
| **Clipboard** | Send the text you copied on your computer to the other computer |
| **fps** | Shows how many screen updates per second you receive |
| **X** | Disconnect |

---

## 5. If it can't connect: connect by IP address

Some networks block direct connections, for example two mobile hotspots or an office or college Wi-Fi that blocks UDP. If **By ID** does not connect, try these in order:

**A. Tailscale or ZeroTier (free, recommended)**

1. Install [Tailscale](https://tailscale.com/download) (or ZeroTier) on **both** computers and sign in to the same account or network.
2. On the sharing computer, click **Share**. Under **Allow connect by IP**, PrismShare shows its IP addresses. A Tailscale address starts with `100.`.
3. On the other computer, click **Connect** and open the **By IP address** tab.
4. Type that **Address** and the **Passcode**. Leave **Port** at `47800`. Click **Connect**.

<p align="center"><img src="docs/images/connect-ip.png" alt="Connect to a screen by IP address" width="760"></p>

**B. Same office or home network (LAN):** use the `192.168.x.x` address shown on the sharing computer, in the same way.

**C. Another network:** for example, use a phone hotspot on one side.

**D. Your own relay server (advanced):** paste the relay's 64-character key in **Settings → Relay** on **both** computers.

---

## 6. Settings

Click **Settings** at the top right of the Home screen.

<p align="center"><img src="docs/images/settings.png" alt="PrismShare Settings" width="760"></p>

| Setting | What it does |
|---|---|
| **Device name** | The name the other person sees when you connect |
| **Max frame rate** | Upper limit for screen updates per second. Lower it on slow computers or connections |
| **Quality** | **Auto** adapts to the connection. **High** or **Low** fixes the level |
| **Allow connect by IP** / **Port** | Lets others connect by IP address (Tailscale, ZeroTier, LAN). Default port: `47800` |
| **Clipboard sync** | Shares copied **text** in both directions, only while a session is active |
| **Relay (optional)** | Used only when a direct connection fails. Paste the same key on both computers |
| **Run network test** | Checks whether direct connections are likely to work on this network |
| **Open logs folder** | Opens the log files, which help when reporting a problem |

Click **Save** after you change something.

---

## 7. Safety and privacy

- **Nobody can connect without your passcode**, and you still have to click **Allow** for every connection.
- The connection is **peer-to-peer and end-to-end encrypted**. PrismStack runs no server that your screen passes through.
- **No account, no ads and no tracking.**
- You always see when someone is connected (red bar and border), and you can end the session at once with **Ctrl + Alt + Shift + X**.
- **Never give your ID and passcode to someone you don't know or trust**, for example a stranger who calls you claiming to be "tech support".

---

## 8. Limits

These are Windows rules, not bugs:

- **Ctrl + Alt + Del** cannot be sent by any app.
- Windows that run as administrator (such as Task Manager) and UAC prompts on the shared computer can't be controlled, unless PrismShare itself was started with **Run as administrator**.

---

## 9. Updates

New versions are published in the [**Latest** release](https://github.com/prismstack-tech/PrismShare-Release/releases/tag/Latest). The installer adds **PrismShare Updater**, which downloads the newest version from `https://github.com/prismstack-tech/PrismShare-Release/releases/download/Latest/` and installs it.

- **Automatically:** if you ticked **Check for PrismShare updates when I sign in to Windows**, the updater checks every time you sign in. It says nothing when PrismShare is up to date. When a new version is available, it asks **Update now?**
- **By hand:** Start menu → **PrismShare** → **Check for PrismShare updates**. The updater shows the installed and the new version. Click **Update**, wait for the download, then click **Finish**.
- **With a new installer:** run a newer `PrismShare-Setup-<version>.exe`. It upgrades the installed PrismShare and keeps your settings.

If PrismShare is open during an update, you are asked to close it. Any active remote session ends. Your settings, ID and logs are kept.

---

## 10. Uninstall

**Installed with the installer:** open **Settings → Apps → Installed apps**, find **PrismShare**, click **⋯ → Uninstall**. You can also use Start menu → **PrismShare** → **Uninstall PrismShare**.

- If PrismShare is running, you are asked to close it first.
- At the end you are asked whether to delete your settings and logs as well (`%APPDATA%\PrismShare`). Choose **No** to keep them for a later reinstall.

**Portable exe:** delete `PrismShare-1.0.0.exe`. To remove settings and logs too, paste `%APPDATA%\PrismShare` into the File Explorer address bar and delete that folder.

---

## 11. Troubleshooting

| Problem | Fix |
|---|---|
| "Windows protected your PC" | Click **More info**, then **Run anyway** |
| Antivirus blocks or deletes the file | The app is not code-signed yet. Check the SHA-256 hash ([section 1](#1-download)), then allow the file in your antivirus |
| "Wrong ID or passcode" | The passcode changes after every session and when sharing restarts. Ask for the current one |
| It keeps trying and doesn't connect | Use Tailscale and **By IP address** ([section 5](#5-if-it-cant-connect-connect-by-ip-address)) |
| Black screen after connecting | Wait 1–2 seconds. If it stays black, set **Quality: Low** |
| Slow or choppy picture | Lower **Quality** or **Max frame rate**. Close video calls and downloads on both computers |
| The mouse or keyboard does nothing | **Request control** was not ticked, or the other person allowed viewing only. Disconnect and connect again with control |
| Can't click an admin window on the other computer | See [Limits](#8-limits) |
| "Could not check for PrismShare updates" | No internet connection, or GitHub is blocked on this network. Try again later, or download the new installer from this page |
| The installer says PrismShare must be closed | Click **OK** to close it, or close PrismShare yourself (also from the notification area) and try again |

Reporting a problem? Open **Settings → Open logs folder** and send the log files along with a description.

---

## 12. For maintainers: building the installer and publishing updates

The installer is made with [Inno Setup 6](https://jrsoftware.org/isinfo.php). Its sources are in [`installer/`](installer):

| File | Purpose |
|---|---|
| `installer/PrismShare.iss` | The setup: install, upgrade, uninstall, shortcuts, sign-in update check |
| `installer/Updater.iss` | `PrismShare-Updater.exe`: finds and installs the newest version from the **Latest** release |
| `installer/common.iss` | Shared settings (app GUID, GitHub URLs, version and process helpers) |
| `installer/build.ps1` | Builds both and writes `PrismShare-Setup-<version>.exe` and its `.sha256` |
| `installer/assets/` | Icon and wizard images |

**Build the installer for a new version**

1. Copy `PrismShare-<version>.exe` and `PrismShare-<version>.exe.sha256` from `PrismShare-Code\release\` into this folder.
2. Run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File installer\build.ps1
   ```

   It takes the highest `PrismShare-<version>.exe` here (or pass `-Version 1.0.1`), checks its SHA-256, and creates `PrismShare-Setup-<version>.exe` and `PrismShare-Setup-<version>.exe.sha256`.

**Publish an update for installed copies**

Upload these files to the GitHub release with the tag **`Latest`** (Releases → Latest → Edit → attach files):

- `PrismShare-<version>.exe`: **required**. The updater picks the highest `PrismShare-<version>.exe` in that release.
- `PrismShare-<version>.exe.sha256`: recommended. The updater then refuses a download whose SHA-256 does not match.
- `PrismShare-Setup-<version>.exe`: for new users (the updater ignores it).

Older exe files can stay in the release or be deleted. Only the highest version is used.

> Do not change `AppGuid` in `installer/common.iss`. Windows uses it to recognise an installed PrismShare. With a new GUID, a new setup installs a second copy instead of upgrading.

---

<p align="center">
  © 2026 PrismStack Technology Pvt. Ltd. PrismShare™ is a trademark of PrismStack Technology Pvt. Ltd.
</p>
