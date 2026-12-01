# GitHub 账号连接与发布步骤

当前只有本地 Git 仓库、main 分支和 v0.1.0 标签；**没有 GitHub 远程仓库，也没有上传任何代码或安装包**。只有你明确确认后才执行上传。不要把整个旧项目父目录拖到 GitHub；只选择本项目根目录（含 Package.swift、README.md、LICENSE 的 CodexQuota 文件夹）。

## 第一步：连接自己的账号（可先做，不会自动上传）

1. 从 [GitHub Desktop 官方网站](https://desktop.github.com/)下载安装 GitHub Desktop。
2. 打开它，选择 **GitHub Desktop → Settings → Accounts → Sign Into GitHub.com**。
3. 选择 **Continue With Browser**，在 GitHub 官方网页上登录；需要时由你自己输入二次验证。
4. 按网页提示返回 GitHub Desktop。不要把密码、验证码或 Token 发到聊天里。
5. 在 **Settings → Git** 中选择你的公开显示名称和 GitHub 的隐私邮箱（noreply）。当前初始提交使用通用的 `CodexQuota contributors <contributors@codexquota.invalid>`，避免未经确认发布你的真实邮箱。该地址是非真实占位身份；如需作者归属，发布前由你决定是否更改并重建标签，不要直接改全局设置来重写其他项目。

账号登录只连接 GitHub Desktop；本项目不会从中读取凭证。步骤依据 [GitHub 官方登录文档](https://docs.github.com/en/desktop/installing-and-authenticating-to-github-desktop/authenticating-to-github-in-github-desktop)。

## 第二步：导入本地项目（仍不会上传）

1. 选择 **File → Add Local Repository… → Choose…**。
2. 选择本项目的 **CodexQuota** 文件夹。
3. 点击 **Add Repository**。
4. 在 History 查看初始提交；检查 Changes，没有意外文件。dist、release、.build 被忽略，不属于源码提交。

也可以把 CodexQuota 文件夹拖到 GitHub Desktop 窗口中。参见 [GitHub 官方导入说明](https://docs.github.com/en/desktop/adding-and-cloning-repositories/adding-a-repository-from-your-local-computer-to-github-desktop)。

## 第三步：你确认后才上传

建议先建立 **Private（私有）仓库**复核，再转公开。即使上传私有仓库，也会将代码发送到 GitHub，需要你确认。

1. 在 GitHub Desktop 点击 **Publish repository**，名称填写 **CodexQuota**，账户选择你自己。
2. 首次建议保留 **Keep this code private**。点击最终 **Publish Repository** 才会上传。
3. 到 GitHub 网页检查 README、License、所有文件和提交作者。按 docs/RELEASE_CHECKLIST.md 补做实机测试。
4. 需要公开时，在仓库 **Settings → General → Danger Zone → Change repository visibility** 中按 GitHub 提示确认。此操作会公开源码和提交历史，请先复核。
5. 在 Settings 的安全功能里开启 private vulnerability reporting、secret scanning / push protection（账号和仓库提供时）。

发布按钮说明见 [GitHub 官方现有项目上传文档](https://docs.github.com/en/desktop/adding-and-cloning-repositories/adding-an-existing-project-to-github-using-github-desktop)。

## 第四步：创建 v0.1.0 预发布

源码上传后，在仓库网页 **Releases → Draft a new release**：

1. 标签使用 **v0.1.0**。本地标签已准备好；如客户端没有上传标签，可在终端项目目录运行 `git push origin v0.1.0`（这也是上传动作，需你确认后再做）。或在网页从相同 main 提交创建该标签。
2. 标题填 **CodexQuota v0.1.0 — Preview**。
3. 把 `docs/RELEASE_NOTES.md` 内容复制到说明框。
4. 从本地 release 文件夹附上 universal DMG、ZIP 和 SHA256SUMS.txt；源码 GitHub 会自动提供，不要上传 .build 或旧版私人目录。
5. 勾选 **Set as a pre-release**。先 **Save draft** 检查，最终 **Publish release** 才公开安装包。

未有 Developer ID 和公证时，在说明顶部保留签名提示。不要声称已经在全部 Mac / Touch Bar 上验证。如果后续重签名，重新打包并生成校验值。

## 建议方案

先私有仓库复核 → 少量可信用户内测 → 完成 Intel / 旧系统 / Touch Bar 实测 → 以 v0.1.0 预览版公开源码。面向普通用户广泛分发前，优先完成 Developer ID 签名和 Apple 公证。没有 Apple 开发者账号也可以先开源，让有开发工具的用户自行构建。
