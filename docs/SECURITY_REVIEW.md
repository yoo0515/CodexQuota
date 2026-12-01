# Security and interface review — 0.1.0

Review scope: this repository's source, fixtures, resources, packaging scripts and generated app; original prototype reviewed for migration risks. Review date: 2026-12-01. This is a source/release hygiene review, not a penetration test or an assurance against all vulnerabilities.

## Quota interface: documented, version-dependent

The app invokes `codex app-server --listen stdio://` and sends only `initialize`, `initialized`, and `account/rateLimits/read`. No thread, turn, model inference, file-write or account-login methods are requested. It uses stdout/stdin pipes rather than opening a TCP/WebSocket listener. Unsupported incoming server requests receive a method-not-found error; notifications and unrelated response IDs are ignored.

OpenAI documents the rate-limit method, the compatible single bucket and multi-bucket responses, `usedPercent`, `windowDurationMins` and `resetsAt`. This is a documented integration surface, not a scraped web page or guessed private HTTPS endpoint. The CLI still labels app-server experimental, and installed-version behavior may change. Known window lengths (300/10080 minutes) are recognized explicitly; only missing-duration legacy windows use primary/secondary fallback.

The existing user's Codex app-server worked during preparation. That does not prove all accounts/providers have rate-limit windows. API-key accounts, workspace limits or future schema changes may be unavailable. The app shows an error/unknown rather than inventing data.

Source: [OpenAI app-server documentation](https://learn.chatgpt.com/docs/app-server). The same documentation notes that existing local/open-source integrations can continue using app-server authentication, while recommending dedicated Sign in with ChatGPT for new integrations. Re-evaluate supported authentication before broad distribution; do not imply that MIT grants access to services or that local login reuse is a permanent platform contract.

## Authentication and trust boundary

CodexQuota never opens auth.json, cookies, Keychain entries, browser profiles or token files. It does not request a token or API key from the user. No login/credential material is copied into this app or release. The selected child Codex is responsible for its own authentication, config, logs and upstream network requests.

The child is a trusted local program running as the current user, not an isolated read-only service. Launching it may initialize its configured integrations and normal app-server state. This app cannot promise zero child-side disk writes or network access. It inherits only a small environment allowlist (user/runtime paths, Codex config location, locale, proxy and TLS settings); API keys or arbitrary token environment variables are not forwarded by this app. Existing Codex config may itself refer to credentials or extensions. Users should review that configuration and only select a trusted executable. Manual selection requires an explicit in-app confirmation; no shell interpolation is used to launch it.

## Retention and error handling

Snapshots are memory-only. Preferences save the chosen executable path and Touch Bar flag; the login plist contains installed helper/app paths. These paths are user-specific at runtime and necessary locally, but never ship in the repository or package. There is no telemetry SDK and no app-owned quota database/log file. This does not disable telemetry/logging already configured in Codex itself or macOS crash reporting.

Child stderr is drained/discarded. Raw RPC error text is replaced by a safe message plus numeric code, avoiding incidental account/path/token disclosure. Decode failures are generalized. Requests have a 20-second timeout; a timeout or broken pipe resets the child. On normal app quit it is terminated, with a delayed kill fallback for a stuck child. The frame buffer is capped at 8 MiB. Refreshes do not overlap through the UI store, and the previous successful snapshot remains visible until a complete response is accepted. Partial/missing windows are explicitly unknown. A failed refresh marks the retained values stale. The app is not hardened against a malicious selected executable; launching one already grants it user privileges.

## Apple private interfaces

The Objective-C bridge dynamically loads DFRFoundation and invokes private system modal/Control Strip selectors. These are **not public supported Apple APIs**. The required `presentSystemModalTouchBar:systemTrayItemIdentifier:` is retained. Availability checks reduce compatibility risk but cannot guarantee future behavior or prevent every framework-level failure. Experimental Touch Bar is opt-in, with independent menu bar/dashboard operation. No App Store compliance is claimed.

## Startup and uninstall

Auto-follow is opt-in, current-user only, and matches Codex's bundle identifier rather than broad process names. It watches desktop app launch events with NSWorkspace, not messages or keystrokes. The helper is inside the app bundle and the plist is generated locally with 0600 permissions. No static developer home path is shipped. Install failure rolls back its plist; UI removal unregisters the helper and removes only its own plist. Settings reset affects only `local.codexquota.app`. Codex, its credentials and the original prototype's independent login agent are untouched. Real-user login-item mutation was intentionally not performed during release preparation; lifecycle tests use a temporary home and mocked launchctl.

## Secret and path review

Source is copied into a separate clean release tree; old build directories, local login agents, UserDefaults, auth stores and logs are not imported. Reviewed token/key/cookie labels and file types, hard-coded home/account paths, test fixtures, image metadata/resources, build products and Git author metadata. Fixtures contain synthetic values and `.invalid` addresses only. The original prototype README contained a personal absolute path; it is not part of this repository's history. Prefix mapping and disabled compiler debug information keep build-machine paths out of release executables.

`scripts/scan-sensitive.sh` checks selected OpenAI/GitHub/AWS/JWT/private-key/assignment patterns, forbidden credential-like filenames and personal home paths in source/resources and the generated app. It prints only filenames/categories. This is heuristic and cannot prove absence of every secret; human review and a final staged-file check remain necessary. Public screenshots use synthetic values only.

## Remaining release risks

- Ad-hoc signatures do not identify a publisher; Developer ID + notarization is pending.
- Physical Touch Bar, Intel runtime and macOS 12 are unverified.
- Local app-server/auth behavior depends on installed Codex versions and account availability.
- The app UI is currently Chinese; English docs do not imply an English UI.
- Follow Codex assumes the installed app stays at the configured location; after moving it, toggle follow off/on. User/system-disabled login items need to be re-enabled in System Settings.
- No independent external security audit or formal service-terms/legal opinion has been obtained.
