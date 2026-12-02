<p align="center"><img src="Resources/AppIcon.png" width="112" alt="CodexQuota icon"></p>
<h1 align="center">CodexQuota</h1>
<p align="center">Your Codex quota, at a glance.</p>
<p align="center"><a href="README.zh-CN.md">简体中文</a> · <a href="LICENSE">MIT</a> · macOS 12+ · Apple Silicon & Intel</p>

A small native macOS app for monitoring Codex's 5-hour and weekly usage windows. Built with Swift and AppKit, with a menu bar readout, a visible dashboard, and optional Touch Bar support.

**Independent community project. Not affiliated with, endorsed by, or an official product of OpenAI.** Version 0.1.0 is an early preview. The interface is currently Simplified Chinese; English documentation is provided.

![Synthetic dashboard and Touch Bar layout preview](docs/screenshots/dashboard.png)
*Actual running macOS app captured in offline demo mode. Values are synthetic; no account is connected. This is not a physical Touch Bar photograph.*

## Why I built this

Codex quota is easy to lose track of during focused work. Opening another screen to check usage interrupts that flow. CodexQuota keeps the two time windows visible, explains when they reset, and preserves the last useful reading during refreshes. This project explores native macOS interaction, resilient local JSON-RPC, and privacy-conscious release engineering. It is a small independent portfolio project, not an official OpenAI product.

## Features

- Remaining quota calculated as `100 - usedPercent`; 5-hour and weekly windows shown as two segmented battery bars.
- Percentage, used percentage (dashboard), reset time in your system time zone, and last successful update.
- Automatic refresh every 60 seconds and manual refresh. Existing values remain visible while a request runs or fails, with a stale-data marker after errors.
- Reconnect after timeout, app-server exit, and system wake. Missing limits stay unknown; passing a reset time never invents a fresh quota.
- Optional “Follow Codex” login helper: show the dashboard when the Codex desktop app starts. Off by default, reversible in Settings.
- Optional system-modal Touch Bar display and Control Strip entry. Off by default and independent of menu bar monitoring.
- No web scraping, analytics SDK, bundled Codex binary, or third-party Swift packages.

## Install

1. Install and sign in to a compatible local Codex app or CLI using a ChatGPT account that supplies rate limits. API-key-only accounts may have no supported windows. Codex must support `app-server --listen stdio://` and `account/rateLimits/read`.
2. Obtain the **universal DMG or ZIP** from the project's Releases tab once a release has been published. This repository's initial preparation has not uploaded any files.
3. Open the DMG and drag **CodexQuota.app** into **Applications**, then launch it. For ZIP, extract and move the app to Applications.
4. A dashboard opens immediately. The menu bar shows `5h … 周 …`; click it for details. Reopening the app brings back the dashboard even if the menu bar is crowded or hidden by the notch.

**Signing:** the prepared preview builds are ad-hoc signed, **not Developer ID signed and not notarized**. macOS may block a downloaded build. If you trust its source and checksum, try opening it once, then use **System Settings → Privacy & Security → Open Anyway**, if offered. Do not disable Gatekeeper globally. Building from source is an alternative. Ad-hoc signature verification checks integrity, not publisher identity. See [distribution notes](docs/DISTRIBUTION.md).

## Use

Click **设置…** (Settings) in the dashboard or menu bar popover:

| Control | Purpose |
| --- | --- |
| 刷新 / 立即刷新 | Refresh quota now |
| 随 Codex 启动时弹出窗口 | Toggle automatic dashboard launch when Codex starts |
| Touch Bar 常驻 | Toggle experimental Touch Bar display |
| 重新显示 Touch Bar | Restore the Touch Bar if another app replaced it |
| 选择 Codex 可执行文件… | Choose a trusted local `codex` executable |
| 恢复自动查找路径 | Clear the custom executable path |
| 卸载自动跟随并重置设置… | Remove this app's login helper, reset preferences and quit |
| 退出 | Quit the monitor; does not turn off an enabled follower |

Default executable lookup checks standard system/user Codex installations, the known ChatGPT-packaged Codex location, Homebrew and `~/.local/bin/codex`. No developer's home directory is hard-coded. An explicit override is authoritative: a missing override produces an error rather than silently using another account installation. Only choose executables you trust; they run with your user permissions.

“Follow Codex” watches **desktop app launches**, not every message, terminal command, or switch to an already-running app. It detects bundle identifier `com.openai.codex` (including distributions whose app filename is ChatGPT.app). No polling or Accessibility permission is needed. Enable it after moving CodexQuota to a stable location. If you move or rename the app later, reopen it and toggle the option off/on. Background login items can also be managed in macOS System Settings. See [uninstall instructions](docs/UNINSTALL.md).

## Data source & privacy

CodexQuota starts a local child process and exchanges newline-delimited JSON-RPC over private stdin/stdout pipes:

```text
codex app-server --listen stdio://
initialize → initialized → account/rateLimits/read
```

The quota method is in the [documented Codex app-server protocol](https://learn.chatgpt.com/docs/app-server). It is **not** an undocumented browser endpoint. Codex calls its own upstream services using the existing local login; CodexQuota does not implement OAuth, copy credentials, inspect cookies, or ask for tokens. No credential files are bundled. Limits and timestamps are kept in memory; preferences contain only the selected local executable path and UI settings. Child stderr is drained and discarded, and raw RPC error messages are not shown or saved.

This still trusts the selected Codex executable and its configuration. App-server may load local configuration and use its own logs/network/auth storage. It is not a security sandbox or a guarantee that the child is side-effect free. Authentication reuse is a compatibility dependency, not a promise of permanent API access. Upstream documentation recommends dedicated Sign in with ChatGPT for new integrations; reassess that path before wider distribution. See [security review](docs/SECURITY_REVIEW.md) and [reporting policy](SECURITY.md).

**Touch Bar uses undocumented Apple private APIs**, including `presentSystemModalTouchBar:systemTrayItemIdentifier:` and DFRFoundation Control Strip functions. They may stop working after OS updates. Selector/symbol checks provide graceful fallback where possible; hardware behavior is not guaranteed. This build is intended for direct distribution, not the Mac App Store. A separate build without the private bridge is the recommended starting point for App Store evaluation.

## Build & test

Requires macOS, Swift 5.9+ / Xcode Command Line Tools, and Python 3 for the offline protocol fixtures. Python is not needed to run the packaged app. There are no downloadable Swift dependencies.

```sh
bash scripts/test.sh
bash scripts/build.sh                 # Universal: arm64 + x86_64
bash scripts/package.sh               # DMG, ZIP and SHA256SUMS.txt in release/
open dist/CodexQuota.app
```

Use `ARCH=arm64 bash scripts/build.sh` or `ARCH=x86_64 bash scripts/build.sh` for a single architecture. `bash scripts/make-icon.sh` regenerates the original geometric icon with Apple's tools. `bash scripts/scan-sensitive.sh` checks source and release files for selected credential/path patterns; it supplements human review, not a comprehensive security guarantee.

```sh
dist/CodexQuota.app/Contents/MacOS/QuotaBar --check   # One real quota read; requires your local login
open dist/CodexQuota.app --args --demo              # Offline dashboard, synthetic data
```

Tests cover quota window mapping, missing data, percentage bounds, safe error display, refresh state, pipe framing, reconnect, timeout/process exit, portable executable lookup, and login-agent install/remove/rollback with an isolated temporary home and mocked launchctl. They do not alter real login items or require an account. [Validation report](docs/RELEASE_CHECKLIST.md) distinguishes actual tests from remaining hardware checks.

## Compatibility

The monitor and helper target **macOS 12+**, and the release contains **arm64 and x86_64** slices. The installed Codex version may require a newer macOS. An OS deployment target and successful Intel cross-compilation do not prove runtime behavior on every Mac. Touch Bar requires compatible physical hardware and private system APIs. Menu bar/dashboard monitoring works independently. Intel, macOS 12, and physical Touch Bar validation are pending; see the validation report.

## Screenshots, contributions & license

The preview uses invented quota data. Put future redacted dashboard/menu-bar captures in `docs/screenshots/`; the [screenshot guide](docs/screenshots/README.md) explains what to hide. Do not upload screenshots of accounts or other apps without review.

Bug reports and pull requests are welcome after the repository is published. Include macOS version, chip, Codex version and steps; remove all personal data. Read [CONTRIBUTING.md](CONTRIBUTING.md), [third-party notices](THIRD_PARTY_NOTICES.md), and [publishing guide](docs/PUBLISHING.zh-CN.md).

MIT © 2026 CodexQuota contributors. “Codex” and other product names belong to their respective owners. MIT covers this project's code and original icon, not OpenAI services, Apple's frameworks, private-API stability or third-party trademarks.
