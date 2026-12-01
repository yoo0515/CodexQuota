# CI coverage / 持续集成

The workflow in `.github/workflows/ci.yml` uses supported standard GitHub-hosted labels, checked against GitHub's published runner list on 2026-12-01:

| Runner | Runtime OS | Architecture |
| --- | --- | --- |
| `macos-15` | macOS 15 | Apple Silicon / arm64 |
| `macos-15-intel` | macOS 15 | Intel / x86_64 |
| `macos-26` | macOS 26 | Apple Silicon / arm64 |

Every matrix entry runs the same offline protocol/state/login-agent tests, universal app build and sensitive-data scan. Environment details are printed in the job log. Tests are not skipped, marked optional or allowed to fail. `fail-fast: false` prevents one failed platform from cancelling the others; it does **not** turn a failure into a success. Each job has a 20-minute limit to avoid hanging indefinitely.

`actions/checkout` is the only JavaScript action. It is pinned to the reviewed v7.0.1 commit (`3d3c42e5aac5ba805825da76410c181273ba90b1`), whose `action.yml` specifies `node24`. This removes the old checkout v4 Node.js 20 dependency without suppressing deprecation warnings or changing app runtime dependencies. The repository token has only `contents: read`, with `persist-credentials: false`.

## macOS 14 and older systems

`macos-14` is no longer listed as a supported standard GitHub-hosted environment. Renaming it to a fabricated label cannot restore OS 14 testing. The supported replacement adds native Intel coverage and a second macOS generation. This is not a macOS 14 runtime test.

The app's existing macOS 12 deployment target is unchanged; it checks compilation against that minimum, not actual runtime behavior on macOS 12/14. Older-OS compatibility still needs a physical Mac or an appropriately secured self-hosted runner. No self-hosted runner is installed or automatically enabled by this workflow. Never attach a personal self-hosted Mac to untrusted pull-request code without a separate security review.

## Checking results / 如何检查

Open the repository's **Actions → Build and test**, select the run matching the latest commit, and wait for all three `verify` jobs. Each should show a green tick. Click a job to inspect **Run offline tests**, **Build universal app** and **Scan source and app for sensitive data**. A queued or running job is not yet a pass. A cancelled run is not proof that every test failed; inspect the individual job conclusions and annotations.

Private repository results require an authenticated account with access. GitHub Desktop's Git authentication may permit pushing code without granting this agent REST API visibility; in that case the owner must check the signed-in web page. No extra token should be pasted into chat.

打开仓库 **Actions → Build and test**，选择最新提交对应的运行记录，确认三个 verify 任务全部绿色。某个平台失败后，其余平台仍会继续测试；这不会隐藏失败。旧版 macOS 与 Touch Bar 实机测试仍需另外进行。

Sources: [GitHub-hosted runner reference](https://docs.github.com/en/actions/reference/runners/github-hosted-runners), [runner images](https://github.com/actions/runner-images), [checkout v7.0.1](https://github.com/actions/checkout/releases/tag/v7.0.1), [action runtime declaration](https://github.com/actions/checkout/blob/v7.0.1/action.yml).
