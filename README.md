# Google One BillingClient Frida Kit (MuMu 12 / 15)

Injects a local Frida script into **Google One** (`com.google.android.apps.subscriptions.red`) on a rooted x86_64 Android emulator (MuMu Player 12 / 15) and invokes `BillingClient` (`queryProductDetailsAsync` + `launchBillingFlow`) to open the Google Play Store checkout sheet for a chosen plan.

**Does not auto-click Subscribe** — the Play Store confirmation sheet stays on-screen for manual review.

## Requirements

- **Windows 10/11** with **Python 3.10+**
- **MuMu Player 12 or 15** (`x86_64`, Android 12 or 15)
- **Rooted ADB** (`root_permission=true` in MuMu — handled automatically by `setup_and_run.ps1`)
- Inside MuMu: signed into **Google Play Store** with a secondary Google account + **Google One** installed

## Quick Start

1. Download `Gemini_MuMu_Kit.zip` from [Releases](https://github.com/BBRenxo/g1-mumu-kit/releases/tag/v1.0.0) (or clone this repo).
2. Run the bootstrapper in PowerShell:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup_and_run.ps1
   ```
   This installs `frida` / `frida-tools`, locates MuMu (or offers `winget install Netease.MuMuPlayer`), enables `root_permission=true`, restarts VM `0` if needed, connects `adb root`, and launches `main.py`.

## Direct CLI Usage

```powershell
python -m pip install -r requirements.txt
python main.py                  # Interactive plan menu
python main.py --plan pro_6m    # Pro 5TB (6-month free trial)
python main.py --plan pro_12m   # Pro 5TB (12-month free trial)
python main.py --renew --plan pro_6m   # Stack onto an existing subscription (ReplacementMode = 5)
python main.py --serial emulator-5554  # Target a specific ADB serial
```

## Menu Controls

Plans are grouped by **Plus / Pro / Ultra 5x / Ultra 20x** from `PLANS` in `frida.js`:

| Input | Action |
|-------|--------|
| Number or plan ID | Launch Play Store checkout sheet for that plan |
| `s` | Toggle renewal stacking (`STACK=true` / `ReplacementMode=5`) |
| `a` | Attach YouTube Premium add-on |
| `e` | Re-run environment check |
| `g` | Force-stop, relaunch, and re-attach Google One |
| `q` | Quit |

## Plan Notes

- **Free (`$0`) Extended Free Trials (`eft`):**
  - **Pro 5 TB:** `pro_12m` (12 mo free), `pro_6m` (6 mo free), `pro_6m_2`, `pro_6m_ss`, `pro_play_3m` (3 mo free)
  - **Plus 2 TB / 400 GB:** `plus_6m`, `plus_3m`, `plus_2tb_6m`, `helium_12m`, `helium_6m`, `helium_3m`, `helium_1m`
- **Ultra (`20 TB` / `30 TB`):**
  - The `.acq` intro-price Ultra SKUs (`g1.20tb.*.acq`, `g1.ai.ultra.*.acq`) are server-side gated/retired on many accounts (`n=0` / `no_offer`).
  - `ultra_20tb_play` (`g1.play.20tb`) and `ultra_20tb` (`g1.20tb`) are live base SKUs (`$99.99/mo`, no `$0` trial offer attached on Play Store).

## Files

| File | Purpose |
|------|---------|
| `main.py` | Host controller: ADB discovery, MuMu `adb root` support, `frida-server` staging, menu, and injection |
| `frida.js` | Frida agent: `PLANS` table and `BillingClient` hooks |
| `module_b64.py` | Base64-encoded `module_521.apk` (`BillingClient 5.2.1` DEX) |
| `setup_and_run.ps1` | Windows PowerShell setup & launcher |
| `README_FOR_AI.md` | Detailed architecture & AI assistant handoff guide |
| `requirements.txt` | Python dependencies (`frida`, `frida-tools`) |

Device paths used at runtime:
- `/data/local/tmp/module_521.apk`
- `/data/local/tmp/frida-server`
