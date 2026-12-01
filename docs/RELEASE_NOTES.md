# CodexQuota v0.1.0 — Preview / 预览版

**Ad-hoc signed only. Not Developer ID signed or notarized. macOS may block downloads. / 仅 ad-hoc 签名，无 Developer ID 与 Apple 公证，网络下载后可能被系统阻止。**

Native macOS menu bar and dashboard monitor for Codex's 5-hour and weekly quota, with an optional Touch Bar layout. Uses the local Codex app-server, not browser scraping. Requires a separately installed compatible Codex and an existing supported ChatGPT login. Independent project, not an official OpenAI app.

原生 macOS 额度窗口、菜单栏和可选 Touch Bar，通过本机 Codex app-server 读取额度，刷新时保留旧数据。可选随 Codex 启动，支持卸载自动跟随和设置。界面目前为简体中文，提供英文文档。

- Universal arm64 + x86_64 package; monitor target macOS 12+, subject to Codex's own requirements.
- Offline protocol/state/login-agent tests and native Apple Silicon validation recorded in the repository.
- Intel runtime, macOS 12 and physical Touch Bar remain unverified. Touch Bar depends on private Apple APIs.
- No embedded Codex executable, credentials, telemetry SDK or third-party Swift packages.

Install: drag the app to Applications and open it. Enable follow/Touch Bar in 设置… if desired. See README for per-app Gatekeeper guidance, source builds and known limitations. Verify downloads with `shasum -a 256 -c SHA256SUMS.txt` in the folder containing both downloads.

Uninstall: 设置… → 卸载自动跟随并重置设置… → 重置并退出, then move the app to Trash. This does not remove Codex or its login.

MIT. Review THIRD_PARTY_NOTICES.md. This is an early preview; please submit redacted issue reports without tokens, logs or account screenshots.
