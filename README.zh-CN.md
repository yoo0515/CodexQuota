<p align="center"><img src="Resources/AppIcon.png" width="112" alt="CodexQuota 图标"></p>
<h1 align="center">CodexQuota</h1>
<p align="center">一眼查看 Codex 剩余额度。</p>
<p align="center"><a href="README.md">English</a> · <a href="LICENSE">MIT</a> · macOS 12+ · Apple Silicon / Intel</p>

原生 Swift / AppKit macOS 小工具：在菜单栏、独立窗口和可选的 Touch Bar 中查看 Codex 的 5 小时与周额度。

**独立社区项目，与 OpenAI 无隶属或官方背书关系。** v0.1.0 是早期预览版，应用界面目前为简体中文，提供中英文文档。

![额度窗口与 Touch Bar 布局演示](docs/screenshots/dashboard.png)
*真实运行窗口截图，使用离线演示模式；额度为虚构数据，未连接账户，不是 Touch Bar 实机照片。*

## 设计初衷

专注使用 Codex 时，很容易忘记当前剩余额度；频繁切换页面查看用量又会打断工作。CodexQuota 把 5 小时和周额度放在随手可见的位置，清楚显示重置时间，并在刷新或连接失败时保留最后一次有效数据。作为我的第一个开源作品集项目，它围绕原生 macOS 交互、本机 JSON-RPC 通信、异常恢复和隐私友好的软件分发展开。

## 功能

- 两行分段电量条：5 小时、周限额；剩余额度按 `100 - usedPercent` 计算。
- 显示剩余百分比、已用百分比（窗口中）、重置时间与最后成功更新时间；时间使用系统时区。
- 每 60 秒自动刷新，也支持手动刷新。请求中保留旧数据；失败显示旧数据标记，成功后整体替换。
- 超时、子进程退出、系统唤醒后重新连接。缺失窗口显示未知，不在重置时间到达时伪造额度恢复。
- 可选“随 Codex 启动时弹出窗口”，默认关闭，可以随时卸载。
- 可选 Touch Bar 系统模态显示和 Control Strip 入口，默认关闭。
- 无网页抓取、统计 SDK 或第三方 Swift 包；不附带 Codex 可执行文件。

## 安装

1. 先安装兼容的 Codex App 或 CLI，并使用能返回额度的 ChatGPT 账户登录。仅使用 API Key 的账户可能没有相应额度窗口。Codex 需要支持 `app-server --listen stdio://` 和 `account/rateLimits/read`。
2. 项目正式发布后，在 GitHub 项目的 **Releases** 页面下载 **universal DMG 或 ZIP**。当前准备工作尚未上传任何文件。
3. 打开 DMG，把 **CodexQuota.app** 拖到 **Applications（应用程序）**；ZIP 则先解压再移动 App。
4. 双击 App，直接出现额度窗口。屏幕顶部菜单栏显示 `5h … 周 …`，点击可查看详情。菜单栏被刘海或其他图标挤住时，重新双击 App 也能显示窗口。

**签名情况：** 当前预览包只有 ad-hoc 签名，**没有 Developer ID 签名，也没有 Apple 公证**。从网络下载后可能被 macOS 阻止。如果你信任源码且核对了校验值，可先尝试启动，再到 **系统设置 → 隐私与安全性 → 仍要打开**（系统提供该选项时）。不要全局关闭 Gatekeeper。也可自行从源码构建。ad-hoc 签名检查完整性，不证明发布者身份。参见[分发说明](docs/DISTRIBUTION.md)。

## 使用

点击额度窗口或菜单栏弹窗中的 **设置…**：

| 选项 | 作用 |
| --- | --- |
| 刷新 / 立即刷新 | 立即读取一次额度 |
| 随 Codex 启动时弹出窗口 | 开启或关闭自动跟随 |
| Touch Bar 常驻 | 开启或关闭实验性 Touch Bar 显示 |
| 重新显示 Touch Bar | 被其他应用替换后手动恢复 |
| 选择 Codex 可执行文件… | 指定你信任的本机 codex 文件 |
| 恢复自动查找路径 | 清除手动路径 |
| 卸载自动跟随并重置设置… | 移除本工具的登录代理、清空设置并退出 |
| 退出 | 关闭监控；已开启的跟随设置继续保留 |

程序自动查找系统和当前用户目录中的 Codex、已知的 ChatGPT 内置 Codex 路径、Homebrew 以及 `~/.local/bin/codex`，不绑定开发者私人目录。手动指定路径后，如果文件丢失会报错，不会偷偷切换到其他安装。所选文件以你的用户权限运行，只选择可信的 Codex 文件。

“自动跟随”监听 **Codex 桌面应用启动**，不是每次发消息、终端命令或切换回已运行的窗口。匹配 `com.openai.codex`，也支持文件名为 ChatGPT.app 的 Codex 发行形态；不把普通 ChatGPT 的名称当作判断依据。不轮询、不要求辅助功能权限。请先把 CodexQuota 放在固定位置再启用。移动或重命名后，重新打开并关闭、开启该选项来更新路径。macOS 的登录项设置也可以管理后台运行。详见[卸载说明](docs/UNINSTALL.md)。

## 数据来源与隐私

通过本机子进程的 stdin/stdout 管道交换逐行 JSON-RPC：

```text
codex app-server --listen stdio://
initialize → initialized → account/rateLimits/read
```

额度读取使用 [Codex 官方文档中的 app-server 协议](https://learn.chatgpt.com/docs/app-server)，不是未公开网页接口。由 Codex 负责使用已有本机登录访问上游服务；本工具不实现登录、不复制凭证、不读取 Cookie、不索要 Token。额度和时间只在内存中保存；偏好设置只保存自选可执行文件路径、Touch Bar 等界面设置。子进程 stderr 丢弃，不保存原始 RPC 错误信息。

仍然需要信任所选 Codex 及其配置：它可能自行读取配置、联网、保存认证或日志。这个工具不是安全沙箱，也不能保证子进程完全没有副作用。复用本机登录有上游兼容性依赖；官方文档建议新集成评估独立的 Sign in with ChatGPT，扩大分发前应重新评估。详见[安全审查](docs/SECURITY_REVIEW.md)和[安全报告说明](SECURITY.md)。

**Touch Bar 依赖 Apple 未公开私有接口**，包括 `presentSystemModalTouchBar:systemTrayItemIdentifier:` 和 DFRFoundation。系统升级可能使它失效；代码检查 selector / symbol，尽可能回退到菜单栏和窗口，但不能保证所有硬件组合。此版本面向直接分发，不适合作为 Mac App Store 提交版本；如需上架，应单独构建去除私有桥接的版本并重新审查。

## 从源码构建

需要 macOS、Swift 5.9+ / Xcode Command Line Tools。离线协议测试需要 Python 3，最终 App 运行不需要 Python。没有需要下载的 Swift 第三方依赖。

```sh
bash scripts/test.sh
bash scripts/build.sh                 # 同时编译 arm64 与 x86_64
bash scripts/package.sh               # release/ 中生成 DMG、ZIP、SHA256SUMS.txt
open dist/CodexQuota.app
```

单架构构建：`ARCH=arm64 bash scripts/build.sh` 或 `ARCH=x86_64 bash scripts/build.sh`。`bash scripts/make-icon.sh` 用 Apple 工具重新生成原创图标；`bash scripts/scan-sensitive.sh` 检查部分凭证和私人路径模式，不能代替人工审查。

```sh
dist/CodexQuota.app/Contents/MacOS/QuotaBar --check   # 用本机登录真实查询一次
open dist/CodexQuota.app --args --demo              # 不联网的演示数据窗口
```

测试覆盖窗口映射、空值、百分比边界、错误脱敏、刷新状态、管道拆包、重连、超时与退出、可移植路径查找和登录代理安装/移除/失败回滚。登录项测试在临时目录中运行并模拟 launchctl，不触碰真实登录项、不要求账号。[验证记录](docs/RELEASE_CHECKLIST.md)区分已完成测试和待实机检查。

## 系统兼容性

监控 App 和后台助手的编译目标为 **macOS 12+**，发布包包含 **arm64 / x86_64**。Codex 自身可能要求更高版本系统。成功交叉编译或设置最低系统版本，不等于所有 Mac 都已实机验证。Touch Bar 需要兼容的实体硬件与私有接口；没有 Touch Bar 也可使用菜单栏和窗口。Intel、macOS 12 和 Touch Bar 实机仍需验证。

## 截图、贡献与授权

`docs/screenshots/` 是截图位置，当前只放虚构数据预览。提交真实窗口或 Touch Bar 照片前，请按[截图指南](docs/screenshots/README.md)移除账户、桌面和其他应用信息。

发布后欢迎提交问题和 PR；附系统版本、芯片、Codex 版本与复现步骤，先移除私人信息。参见[贡献指南](CONTRIBUTING.md)、[第三方声明](THIRD_PARTY_NOTICES.md)和[GitHub 发布步骤](docs/PUBLISHING.zh-CN.md)。

MIT © 2026 CodexQuota contributors。MIT 授权范围是本项目代码和原创图标，不包含 OpenAI 服务、Apple 系统框架、私有接口的稳定性或第三方商标。
