# v0.1.0 release review / 发布检查记录

Date: 2026-12-01. Result: **ready for owner review and a limited preview; not a claim of general production compatibility.** No code or artifacts have been uploaded. This record contains no real account quota values or local personal paths.

## 1. Existing code and working installation

Preserved menu bar, visible dashboard, two-row bars, percentage/reset display, local JSON-RPC, stale snapshot behavior and optional Touch Bar. The running personal prototype remains separate from this clean project. Its source/app were backed up outside this repository; its process and old login helper were not replaced or disabled. The release uses separate app/login identifiers to avoid overwriting its settings.

Fixes include portable executable search, optional/removable follow-at-login, safe RPC error display, a duplicate-window fallback edge case, environment allowlisting, login-agent rollback, an explicit trusted-executable confirmation and a generated preview that never connects to an account.

## 2. Data source safety and public/private interfaces

Quota: documented `account/rateLimits/read` via the local Codex app-server, with initialize/initialized handshake. Real read succeeded on this machine. No browser scraping or direct private web endpoint. Still depends on installed Codex version, local authentication/configuration and upstream availability. App-server's own startup/help is marked experimental; no perpetual compatibility guarantee.

Touch Bar: private Apple selectors and DFRFoundation are used. This limitation is explicit in both READMEs; experimental display is opt-in. Direct distribution is the current plan, not App Store submission. See SECURITY_REVIEW.md.

## 3. Sensitive information review

Clean source tree, fixtures, resources and built app reviewed for credential-like files, tokens/keys/cookies, personal account/email values, absolute home paths and embedded build paths. The original personal-path README and local settings are not imported into Git history. Offline pattern scanning passed; raw errors are sanitized. Synthetic fixture addresses use `.invalid`; no real account screenshot is included. Git authorship is generic, not the owner's real email. No credentials are needed for build/test/package. This is a heuristic plus source review, not a mathematical guarantee that no secret can ever exist.

## 4. Directory layout and ignore rules

`Sources/`: Swift UI/model/transport and minimal Objective-C bridge.
`Resources/`: original icon PNG/ICNS.
`Tests/`: synthetic offline protocol/process/state fixtures.
`scripts/`: build/test/package/icon/scanner/helper sources.
`docs/`: security, install/uninstall, publishing, validation and demo preview.
`.github/workflows/ci.yml`: build/test only, read-only permissions, no release upload.

`.build`, `dist`, `release`, IDE/cache/log files, environment files, private keys/certificates and local backups are ignored. Release binaries are provided separately from source commits. No submodules or external Swift packages.

## 5. English / Chinese documentation and screenshot positions

README.md (English), README.zh-CN.md, installation, use, privacy, troubleshooting/limitations, build instructions, license and screenshot guide are present. App interface is currently Chinese; full UI localization is not claimed. `docs/screenshots/preview.png` is rendered from the real view using synthetic values and labeled as a preview, not a hardware photograph.

## 6. App icon

Original pure-white macOS-style tile with a single three-cell battery, two filled cells and a pink-to-purple gradient. PNG and ICNS included, backed by an editable AppKit drawing script. Inspected visually and bundled in Info.plist; no third-party logo or image asset is used.

## 7. Automatic startup, refresh, errors and uninstall

Follow-at-login is opt-in. NSWorkspace watches only desktop app launches matching `com.openai.codex`, without polling. The helper is inside the installed bundle; launchctl plist paths are generated for each user and app location, not the developer's Desktop. A moved app requires toggling follow off/on. User-disabled background items need attention in System Settings.

Automated tests cover install/remove/rollback with an isolated temporary home and mocked launchctl; they do not alter the owner's working login items. Tests cover timeout/process exit/reconnect, missing limits, safe errors, no overlapping refresh and retained old data. Refresh interval is 60 seconds in source; wake reconnect remains implemented. Actual sleep/wake and newly installed user login-session behavior remain manual checks. Uninstall/reset menu unregisters only this version's own agent, clears its preferences and exits; Finder can remove the app. A fallback Terminal procedure is documented. The prototype's different agent is deliberately untouched.

## 8. Dependencies and MIT assessment

Only Apple system frameworks and Swift runtime at runtime. No third-party Swift dependency. Codex must be installed independently and is not bundled; upstream Codex is Apache-2.0. Touch Bär's MIT API usage reference is acknowledged with its license retained. Geometric icon is original. MIT is a reasonable project-code license on the reviewed scope; it does not grant OpenAI service access, Apple private-API support, trademark rights or App Store eligibility. No formal legal opinion is represented.

## 9. Packaging, compatibility and signing

Universal App + DMG + ZIP generated. Both monitor and helper have arm64/x86_64 slices. Deployment target is macOS 12.0; installed Codex may require newer macOS. Dynamic libraries link to Apple system locations, not Homebrew or personal build paths. Ad-hoc app/helper signatures verify. No Developer ID, notarization or Gatekeeper approval is claimed. DMG checksum/structure, read-only mount, nested helper, Applications shortcut and version were checked. ZIP extraction/signature and execution from a new path containing spaces passed. SHA256SUMS validates both archives.

## 10. Tests and portability evidence

Environment actually exercised: Apple Silicon, macOS 15.5, Swift 6.1.2 / Command Line Tools. Ten offline test groups passed:

1. 300/10080-minute window mapping and reset timestamp.
2. Codex bucket preference and remaining-percent bounds.
3. Missing/unavailable or wrong windows.
4. Refresh retains old snapshot, rejects overlap and clears error on recovery.
5. Real subprocess pipes: split/coalesced frames, notifications, unrelated IDs, repeated reads/reconnect.
6. Timeout and child exit.
7. Executable lookup for a different synthetic home, spaces and explicit override failure.
8. Login-agent install/remove/rollback, including a path with spaces and a read-only-volume rejection.
9. Legacy window fallback, account-bucket rejection and expired reset handling.
10. RPC error sanitization and invalid JSON handling.

A fresh copy under a different temporary path containing spaces passed offline tests, rebuilt the native App without original caches, and passed source/app path scanning. The universal Intel slice cross-compiled successfully. The release App completed a real quota request. The packaged app executed offline previews from the mounted DMG and separately extracted ZIP. These are meaningful portability checks, **not** tests on a second physical Mac.

Still pending: Intel runtime; macOS 12 runtime; physical Touch Bar; full sleep/wake; actual follow-on-login on a clean user account; downloaded quarantined package/Gatekeeper flow; Developer ID notarized distribution. CI is prepared but has not run on GitHub because nothing has been uploaded.

## 11. Local Git, version and GitHub connection

Independent repository on main, generic local author identity, initial commit and annotated v0.1.0 tag. No configured remote or push. The complete parent prototype is not the repository. PUBLISHING.zh-CN.md explains GitHub Desktop login, adding this local repository without uploading, private-first review and manually creating a preview release only after confirmation. No GitHub password/token has been requested or stored in the project.

## Suggested release decision

Publish source as an independent MIT preview after owner review. Prefer a private repository review and a small external test group before public release. For nontechnical Mac users, Developer ID signing + Apple notarization is the recommended next milestone. Keep a preview label and clear private-API/compatibility disclosures until the pending matrix is tested.
