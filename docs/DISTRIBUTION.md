# Distribution and compatibility

## Current artifacts

Version: 0.1.0 preview. `bash scripts/package.sh` creates a universal DMG, an app ZIP and SHA-256 checksums. The DMG contains CodexQuota.app, an Applications shortcut, installation instructions, MIT license and third-party notices. No Codex binary, login data, developer certificates or custom account settings are bundled.

App and helper have arm64 + x86_64 slices, target macOS 12.0, and link Apple's system frameworks. SwiftPM has zero external dependencies. The monitor is not sandboxed: it must execute a local Codex subprocess, and the private Touch Bar bridge is experimental. Python 3 is a test/build hygiene dependency only, not an installed runtime dependency.

## Signing

Current app/helper signatures are **ad-hoc**. `codesign --verify --deep --strict` validates their integrity but not an identified publisher. No Developer ID signing, Apple notarization, stapled ticket or Mac App Store review has been performed. A DMG created with hdiutil is not automatically signed or notarized. ZIP packaging does not change this.

For trusted preview users, provide checksums, clear signing disclosure and source build instructions. Gatekeeper may block a downloaded file; use the system's per-app “Open Anyway” flow only if the user trusts it. Never suggest turning off Gatekeeper globally or mass-removing quarantine attributes.

## Recommended public release path

1. Test with a small group on another Apple Silicon Mac, Intel, an older supported macOS and physical Touch Bar hardware. Narrow the published support matrix if necessary.
2. For a smooth download experience, obtain an Apple Developer Program membership and **Developer ID Application** certificate. This requires the owner's Apple account and cannot be manufactured locally.
3. Build and sign the helper first, then the outer app with Developer ID, hardened runtime and timestamp. Re-test subprocess launching and private Touch Bar behavior. Do not use `codesign --deep` as a substitute for signing nested executables correctly.
4. Create an archive, submit using `xcrun notarytool` with credentials stored in Keychain, inspect its result and fix any rejection. Staple successful tickets with `xcrun stapler`, then verify with `spctl --assess`. Do not put signing credentials in Git or ask users to paste them into issues.
5. Repackage, checksum and manually upload only after owner approval. App Store distribution needs a separate private-API-free build and a fresh review of sandbox/service requirements.

No upload, certificate use or notarization has been attempted by these scripts. CI only builds and tests; it has read-only repository permissions and no release/token secrets. The GitHub-provided checkout action is pinned to the v7.0.1 commit and uses Node.js 24. It is a CI-only dependency, not part of the app. See [CI coverage](CI.md) for the supported runner matrix and remaining older-OS validation.

## Evidence and limits

Cross-compilation is not Intel runtime validation. A macOS 12 deployment target is not an OS 12 test. A synthetic Touch Bar layout is not hardware validation. Codex's own OS/account requirements may be stricter than this app's, and app-server schemas may change. Do not claim stable cross-machine compatibility until the pending matrix is tested.

References: [Apple Developer ID](https://developer.apple.com/developer-id/), [Apple notarization](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution), [Codex app-server](https://learn.chatgpt.com/docs/app-server).
