# AGENTS.md

## 项目说明

`TestCursorWorkTree` 是用于验证 **Cursor 并行 Agent / worktree** 工作流的极简测试仓库。`main` 分支仅包含 `README.md`，无应用源码、无包管理器、无 Docker/CI 配置。

远程分支 `cursor/ssh-connection-forwarding-error-6d4f` 额外包含 SSH 连接故障排查文档与一次性诊断脚本 `ssh_diagnostic.sh`（非常驻服务）。

## 常用命令

| 操作 | 命令 |
|------|------|
| 查看仓库状态 | `git status` |
| 列出分支 | `git branch -a` |
| 拉取远程分支 | `git fetch origin <branch>` |
| 查看 README | `cat README.md` |

本仓库 **没有** `npm`/`pnpm`/`pip`/`cargo` 依赖，也 **没有** lint、test、build 或 dev server 脚本。

## Cursor Cloud specific instructions

- **无需安装语言运行时或依赖**：VM 启动时的 `update_script` 为无操作（`true`）。不要添加 `npm install` 等命令，除非仓库后续引入了真实的依赖清单。
- **无需启动任何服务**：没有数据库、Redis、HTTP API 或前端 dev server；不要尝试 `docker compose up` 或 `pnpm dev`。
- **端到端验证方式**：确认 `git` 可用、工作区在预期分支、能读取 `README.md`；需要验证 SSH 分支时，可 `git fetch origin cursor/ssh-connection-forwarding-error-6d4f` 后将 `ssh_diagnostic.sh` 导出到临时路径并运行（脚本会尝试连接用户特定的远程主机，在 Cloud VM 中连接失败属预期）。
- **可选远程分支**：`origin/cursor/ssh-connection-forwarding-error-6d4f` 含 `QUICK_FIX_GUIDE.md`、`SSH_CONNECTION_ERROR_ANALYSIS.md`、`ssh_diagnostic.sh`；仅在任务明确要求时再 checkout，避免污染 `main` 工作区。
- **预提交钩子**：无 `.husky`、无 `pre-commit` 配置；`core.hooksPath` 可能指向 Cursor Agent 钩子目录，与仓库内钩子无关。
