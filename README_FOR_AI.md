# Google One / Play Billing Frida Injector — Complete Setup & AI Handoff Guide

## 1. What This Package Does (Mechanism)
This toolkit automates attaching Frida to **Google One** (`com.google.android.apps.subscriptions.red`) inside a rooted **x86_64 Android emulator (MuMu Player 12 / 15)** and invoking Google Play's `BillingClient` (`queryProductDetailsAsync` + `launchBillingFlow`) for specific Google One subscription SKUs and promotional offer IDs.

- **It does NOT auto-click Subscribe** and **does NOT bypass payment validation**: it opens the official Google Play Store checkout sheet for the selected SKU + offer on the emulator so the user can inspect the price/trial terms and tap Subscribe manually.
- **No external network calls** except `pip install` (for `frida` / `frida-tools`) and `github.com/frida/frida/releases` if `frida-server` needs to match the host `frida` version.

## 2. Files Included
- `main.py` — Host controller (already patched for **MuMu 12 / 15**):
  - Auto-locates `adb.exe` (`MuMuPlayer`, `BlueStacks`, `ANDROID_HOME`, `PATH`).
  - Supports **MuMu 15 `adb root`** (`adbd` running as `uid=0`) as well as traditional `su -c` / `su 0`.
  - Fixed `adb shell` quoting in `su_sh()` so `chmod 755` and `frida-server -D` execute cleanly.
  - Polls `_frida_pid()` via `pidof` / `pgrep -f` so daemon startup is never falsely flagged as failed.
  - Fixed `parse_plans()` regex (`offer:"([^"]*)"`) to support base plans with empty `offerId`.
- `frida.js` — Injected JavaScript agent (embeds `frida-java-bridge` at runtime via `main.py`). Defines `PLANS`, loads `BillingClient 5.2.1` from `/data/local/tmp/module_521.apk`, queries Play Store, and calls `launchBillingFlow`.
- `module_b64.py` — Base64-encoded `module_521.apk` (`com.android.billingclient.api` 5.2.1 DEX).
- `requirements.txt` — `frida>=17.9.1`, `frida-tools>=14.8.1`.
- `assets/` — Cached `frida-server-17.27.4-android-x86_64.xz` (auto-extracted or matched by `main.py`).
- `setup_and_run.ps1` — One-shot PowerShell bootstrapper for Windows.

## 3. Prerequisites & Step-by-Step Setup

### Step A — Install MuMu Player (x86_64, Android 12 or 15)
1. Download & install **MuMu Player** from `https://www.mumuplayer.com/` (or run `setup_and_run.ps1`, which can install via `winget` or guide you).
2. Boot the default Android instance (`index 0`) once so Play Store initializes.

### Step B — Enable Root & ADB (Automated by `setup_and_run.ps1`)
MuMu 15 ships with `root_permission` disabled by default and **does not include a `/system/xbin/su` binary** — instead, enabling `root_permission=true` allows `adb root` to restart `adbd` as `uid=0(root)`:
```powershell
& "C:\Program Files\Netease\MuMuPlayer\nx_main\MuMuManager.exe" setting -v 0 -k root_permission -val true
& "C:\Program Files\Netease\MuMuPlayer\nx_main\MuMuManager.exe" control -v 0 restart
# Wait ~15-20s for Android to finish booting, then:
& "C:\Program Files\Netease\MuMuPlayer\nx_main\adb.exe" connect 127.0.0.1:16384
& "C:\Program Files\Netease\MuMuPlayer\nx_main\adb.exe" -s 127.0.0.1:16384 root
```

### Step C — Google Account & Google One (Inside MuMu)
1. Open **Google Play Store** inside MuMu and sign in with a **burner/secondary Google account** (and add a payment method if testing checkout).
2. Install **Google One** (`com.google.android.apps.subscriptions.red`) from Play Store.
   - Note: `BillingClient` always bills to the **active account selected in Play Store** (top-right avatar).

### Step D — Run the Injector
```powershell
python -m pip install -r requirements.txt
python main.py                 # Interactive plan menu
python main.py --plan pro_6m   # Direct one-shot (Pro 5TB, 6-month free trial)
python main.py --plan pro_12m  # Direct one-shot (Pro 5TB, 12-month free trial)
```

## 4. Plan Availability Notes (Verified Against Play Store)
- **Free (`$0`) Extended Free Trials (`eft`):**
  - **Pro 5 TB:** `pro_12m` (12 mo free), `pro_6m` (6 mo free), `pro_6m_2`, `pro_6m_ss`, `pro_play_3m` (3 mo free)
  - **Plus 2 TB / 400 GB:** `plus_6m`, `plus_3m`, `plus_2tb_6m`, `helium_12m`, `helium_6m`, `helium_3m`, `helium_1m`
- **Ultra (`20 TB` / `30 TB`):**
  - The `.acq` intro-price Ultra SKUs (`g1.20tb.*.acq`, `g1.ai.ultra.*.acq`) are server-side gated/retired on many accounts (`pd code=0 n=0` / `no_offer`).
  - `ultra_20tb_play` (`g1.play.20tb`) and `ultra_20tb` (`g1.20tb`) are live base SKUs (`$99.99/mo`, no `$0` trial offer attached on Play Store).

## 5. Instructions for an AI Assistant Unpacking This Zip
If you are an AI assistant helping the user set this up:
1. Extract this archive to a local folder (e.g. `%USERPROFILE%\Downloads\Gemini`).
2. Run `powershell -ExecutionPolicy Bypass -File .\setup_and_run.ps1`.
3. If `setup_and_run.ps1` reports MuMu is not installed, help the user install MuMu Player (`winget install Netease.MuMuPlayer` or from `https://www.mumuplayer.com/`), then re-run `setup_and_run.ps1`.
4. Remind the user to sign into a **secondary Google account** in Play Store inside MuMu and install **Google One**, then run `python main.py --plan pro_6m` (or `python main.py`).
5. Never claim a SKU works without seeing `[g1] pd  code=0  n=1` and `[g1] launched  code=0` in `main.py` output.
