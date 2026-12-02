# Release follow-up — 2026-12-02

Source/resources and every local Git blob, commit and tag, including unreachable objects, passed the selected credential/home-path pattern scan. This supplements source review; it cannot prove absence of every possible sensitive value. Generic contributor identity and synthetic .invalid fixture addresses are intentional. No account store was opened or copied.

MIT and third-party notices remain included. No third-party Swift packages or Codex binary are redistributed. The icon is original. Apple private Touch Bar APIs remain an explicit compatibility limitation.

The universal app targets macOS 12 and contains arm64/x86_64 slices. Native macOS 15.5 Apple Silicon checks are verified locally; Intel and other OS runtime results must be confirmed from the repository's latest Actions run. A configured CI matrix is not evidence that its jobs passed. Physical Touch Bar, actual login/wake on a clean account and quarantined-download behavior remain pending. The app is ad-hoc signed, not Developer ID signed or notarized.

A real running app window was captured with macOS window capture and visually reviewed as docs/screenshots/dashboard.png. It uses the existing offline demo mode and clearly states that no account is connected. No desktop or account information is visible. The earlier synthetic view render remains separately labeled. No GIF is provided: the demo refresh button deliberately does not perform a real request, and an animated simulation would misrepresent live refresh behavior. A meaningful live interaction recording remains a manual follow-up.

All ten offline test groups passed again. Universal packaging and source/app pattern scanning passed. Updated DMG/ZIP/checksums are in release/. Local source review cannot confirm private GitHub Actions conclusions without authenticated access.

No repository visibility, remote release, tag or existing running prototype was changed. README motivation was expanded. Publish only after the owner reviews the materials, confirms CI/hardware limitations, chooses attribution and approves public visibility. Follow PUBLISHING.zh-CN.md for GitHub Desktop and Release instructions.
