<p align="center">
  <img src="./assets/readme/hero.svg" width="100%" alt="NetShecan — a desktop monitor that shows remaining, used and total data for Irancell, Shatel, MCI and TCI, auto-refreshing without manual re-login">
</p>

<p align="center">
  <strong>Remaining · used · total</strong> data for <strong>Irancell</strong>, <strong>Shatel</strong>, <strong>MCI</strong> and <strong>TCI</strong> in one small desktop app — that <strong>keeps itself logged in</strong>.
</p>

---

## Why NetShecan

Mobile and fixed-line data plans hide your quota behind login walls and short-lived tokens. NetShecan is a tray-friendly Windows app that shows the numbers that matter and **renews the provider tokens automatically**, so you never have to re-paste credentials every few hours.

- **Live dashboard** — a big remaining-data ring plus USED / TOTAL cards and the expiry date.
- **Multiple providers** — Irancell, Shatel (MyShatel), MCI (Hamrah-e-Aval), and TCI, switchable from the main screen.
- **Multiple MCI lines** — every number on the MCI account gets a chip under the provider icons; click one to show that line.
- **Automatic refresh** — stores a long-lived refresh token and exchanges it for a fresh access token before it expires; optionally checks Shecan immediately afterward.
- **Other packages** — gift / extra data packages shown separately with their own remaining values.
- **Low-data alert** — plays a sound and restores a hidden/minimized window without stealing focus below your threshold.
- **Tray support** — minimize to the system tray; optional Shecan DNS status check.

---

## How it stays logged in

<p align="center">
  <img src="./assets/readme/workflow.svg" width="100%" alt="NetShecan stores a refresh token, exchanges it for a short-lived access token before expiry, fetches remaining data, and shows the dashboard">
</p>

Each provider exposes a short-lived *access token* and a longer-lived *refresh token*. NetShecan keeps the refresh token in `config.json` and, on every check, renews the access token before it expires:

| Provider | Access token | Refresh token | Auto-refresh lasts |
|---|---|---|---|
| Irancell | 20 h | ~10 years | effectively forever |
| Shatel | 1 h | rotated each use | effectively forever |
| MCI | 30 min | ~30 days | ~30 days |
| TCI | JWT | rotated by refresh | portal-managed |

MCI may eventually need a re-login (about once a month); TCI tokens are managed by its portal. In either case, the bundled Chrome extension makes re-seeding a single click.

---

## Quick start

### Requirements

- **Python 3.10+**
- `pip install -r requirements.txt`

### Run

```bash
python netshecan.py
```

On first run a `config.json` is created next to the app. Copy `config.example.json` to `config.json` and fill in your tokens (see below).

### Tests

```bash
python test_netshecan.py
```

---

## Getting your tokens

Because refresh tokens rotate, the easiest way to seed them is the bundled **Chrome extension**.

### Install the extension (load unpacked)

1. Open `chrome://extensions` and enable **Developer mode**.
2. Click **Load unpacked** and select the `netshecan-chrome-extension/` folder.

### Copy tokens for a provider

1. Log in to the provider in Chrome:
   - Irancell → `https://my.irancell.ir`
   - Shatel → `https://beta.my.shatel.ir`
   - MCI → `https://my.mci.ir`
   - TCI → `https://my.tci.ir`
2. Click the **NetShecan Helper** toolbar icon → **Copy JSON**.
3. In NetShecan, open **Settings** → **Paste from Extension**.

NetShecan reads the clipboard, shows a confirmation of what will be imported, and on **Apply** writes the tokens into `config.json`, switches to the matching provider, and refreshes the inputs. Your aggregation preference and other settings are preserved.

### Manual seeding

Paste tokens into **Settings** (or edit `config.json`). See [`NetShecan-AuthFlow.md`](./NetShecan-AuthFlow.md) for the exact endpoints and where each provider keeps its tokens in the browser's `localStorage`.

> ⚠️ Never commit your real `config.json` — it contains long-lived refresh tokens. Use `config.example.json` as a template.

---

## Configuration

```jsonc
{
  "provider": "irancell",            // active provider: irancell | shatel | mci | tci
  "providers": { /* per-provider tokens + client constants */ },
  "poll_seconds": 300,               // auto check interval (seconds)
  "usage_threshold_mb": 300,         // low-data alert threshold (MB)
  "check_shecan": true,              // run the Shecan DNS check
  "shecan_url": "",
  "minimize_to_tray": false
}
```

### Include Additional Data Packages

A per-provider setting that controls what the headline remaining number counts:

- **Irancell / MCI** (default **OFF**): the main (non-gift) package only.
- **Shatel** (default **ON**): the base plan plus all additional traffic packages.
- **TCI**: the active ADSL plan plus its currently available extra traffic, shown separately under **OTHER PACKAGES**.

Individual packages always appear under **OTHER PACKAGES**, regardless of this setting.

---

## Auth flows

Full, up-to-date authentication and token-refresh documentation for all four providers lives in **[`NetShecan-AuthFlow.md`](./NetShecan-AuthFlow.md)** — including the OTP login steps, refresh requests, data endpoints, and token storage keys.

---

## Building a portable executable

A PyInstaller spec is included.

```bash
pip install -r requirements.txt pyinstaller
pyinstaller NetShecan.spec --noconfirm --clean
```

Output: `dist/NetShecan.exe`. Keep `dist/config.json` next to it — that is where the app reads and writes your settings. The spec does **not** embed `config.json`, so your tokens are never baked into the executable.

### macOS

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt pyinstaller
./build_macos.sh
```

Output: `dist/NetShecan.app` and `dist/NetShecan-<version>-macos-<arch>.dmg`. The Mac app keeps its settings in `~/Library/Application Support/NetShecan/config.json`. With **Minimize to tray** on, minimizing removes the Dock icon and shows a menu-bar icon (Show / Exit); the window itself stays minimized, because Flet's macOS client quits when its window is hidden. The build is ad-hoc signed, so on another Mac right-click the app and choose **Open** the first time.

---

## Project layout

```
netshecan.py                      # main app (Flet UI + providers)
test_netshecan.py                 # unit tests
NetShecan.spec                    # PyInstaller build config
version_info.txt                  # Windows version metadata
config.example.json               # template config (no real tokens)
NetShecan-AuthFlow.md             # provider auth documentation
netshecan-chrome-extension/       # NetShecan Helper Chrome extension
assets/
  readme/                         # this README's visuals (hero, workflow)
  icons/                          # app icon (netshecan-icon.ico/.png)
  providers/                      # per-provider icons used in the UI
  audio/                          # alert sounds (low-usage, shecan)
```

---

## Disclaimer

This project is for personal use and reading one's own account data. It relies on undocumented public web APIs that may change without notice. Use at your own risk, and never share your `config.json`.

---

## License

GPL-3.0-or-later (GNU General Public License, version 3 or any later version).
See [LICENSE](./LICENSE) for the full license text.

You are free to use, study, modify and redistribute this software, provided
that derivative works are also released under the GPL. This is **not** legal
advice — read the full license before distributing.
