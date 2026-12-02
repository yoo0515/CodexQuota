# Screenshot assets / 截图位置

`preview.png` is rendered from QuotaView with invented values and labeled DEMO. It is not a live screenshot. Reproduce it after a build:

```sh
TZ=UTC dist/CodexQuota.app/Contents/MacOS/QuotaBar --render-preview docs/screenshots/preview.png
```

For real screenshots, use `--demo` where possible. Suggested future names: `dashboard.png`, `menubar.png`, `touchbar-photo.jpg`. Review every pixel: remove account names, emails, tokens, desktop file names, notifications, other apps and user-specific paths. Do not use unreviewed real quota/account output in public screenshots. Crop to the app only. Hardware photos must be marked as such; layout previews must never imply hardware validation.

截图建议使用演示模式，裁切到本工具，检查账户、邮箱、桌面文件名、通知及私人路径。真实 Touch Bar 照片与布局演示应明确区分。

`dashboard.png` is an actual macOS window capture of the running app in offline demo mode, visually reviewed on 2026-12-02. It contains synthetic usage, no account connection and no desktop content.
