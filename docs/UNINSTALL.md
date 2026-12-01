# Uninstall / 卸载

## Recommended / 推荐

1. Open CodexQuota. In **设置…**, choose **卸载自动跟随并重置设置…**.
2. Confirm **重置并退出**. This removes only `local.codexquota.follow` and this app's preference domain, then quits the monitor and its app-server child.
3. In Finder → Applications, drag **CodexQuota.app** to Trash. Deleting the app alone does not remove an enabled login agent.

打开 App → 设置 → 卸载自动跟随并重置设置 → 重置并退出，再把 App 移到废纸篓。不会删除 Codex、Codex 登录凭证或其他工具。

The app does not install a system daemon or modify shell profiles. Follow Codex is a current-user LaunchAgent at `~/Library/LaunchAgents/local.codexquota.follow.plist`. Its executable remains inside the app bundle, so there is no separately copied follower binary to clean up. Preferences use bundle identifier `local.codexquota.app`. No quota database or app log files are created by CodexQuota; Codex may keep its own files separately, which are intentionally untouched.

## If the app has already been deleted / 已误删 App

Copy the following into Terminal. These commands target only CodexQuota's own login item and preferences:

```sh
launchctl bootout "gui/$(id -u)/local.codexquota.follow"
rm -f "$HOME/Library/LaunchAgents/local.codexquota.follow.plist"
defaults delete local.codexquota.app
```

“Service not found” or “domain not found” is normal if already removed. If it still appears in System Settings → General → Login Items, reopen Settings after removal. Do not delete `~/.codex` or any Codex/ChatGPT data directory.

## Migration from a personal prototype / 个人原型迁移

Older prototypes may have an independently installed `local.codex.quotabar.follow` job and a `CodexQuotaBar.app`. This release deliberately does not change or remove those items. Do not enable both followers at once unless you want both windows. Keep the prototype until you have tested this release; then stop the old follower and quit the prototype separately. This prevents the open-source preparation from disrupting a working installation.
