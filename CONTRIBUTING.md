# Contributing

Use Swift 5.9+ on macOS. Run `bash scripts/test.sh`, `bash scripts/build.sh` and `bash scripts/scan-sensitive.sh` before proposing changes. The tests need Python 3, but the app does not. Avoid introducing runtime dependencies, login flows, credential collection or private-API expansion without discussion.

Keep quota fetching separate from UI. Never replace unknown limits with invented 100% values. Failed refreshes must retain the prior successful snapshot and visibly mark it stale. Keep follow-at-login opt-in and uninstallable. Use synthetic account data in tests and screenshots.

Do not commit local settings, credentials, logs, signing identities, generated builds or your home directory. Use a GitHub noreply commit email if privacy matters. Report security-sensitive findings privately using SECURITY.md; do not publish real credentials in an issue.

Contributions are accepted under the MIT license. Include required attribution for any reused code and disclose sources. CI builds and tests only; it does not upload a public release automatically.
