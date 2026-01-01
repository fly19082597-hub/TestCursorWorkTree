# SSH连接错误快速修复指南

## 🔴 核心问题

日志显示multiplex转发通道的目标端口解析为 `NaN`，导致SOCKS转发失败。

```
错误: [forwarding][multiplex][127.0.0.1:3113 -> 127.0.0.1:NaN]
原因: An invalid destination host was provided.
```

## ⚡ 快速修复步骤

### 步骤1：检查并更新Cursor
1. 打开Cursor
2. 检查更新：`Help` → `Check for Updates`
3. 更新到最新版本

### 步骤2：更新Remote SSH扩展
1. 打开扩展面板（`Ctrl+Shift+X` / `Cmd+Shift+X`）
2. 搜索 "Remote - SSH"
3. 如果有更新，点击更新
4. 重启Cursor

### 步骤3：清理连接缓存
**Windows:**
```powershell
Remove-Item -Recurse -Force "$env:APPDATA\Cursor\User\globalStorage\ms-vscode-remote.remote-ssh-*"
```

**macOS:**
```bash
rm -rf ~/Library/Application\ Support/Cursor/User/globalStorage/ms-vscode-remote.remote-ssh-*
```

**Linux:**
```bash
rm -rf ~/.config/Cursor/User/globalStorage/ms-vscode-remote.remote-ssh-*
```

### 步骤4：清理远程服务器临时文件
通过SSH终端连接到服务器：
```bash
ssh -p 10105 root@region-42.seetacloud.com
```

然后执行：
```bash
# 清理Cursor相关临时文件
rm -rf /tmp/cursor-remote-*
rm -rf ~/.cursor-server
rm -rf /tmp/cursor-remote-lock.*
```

### 步骤5：配置SSH配置文件
创建或编辑 `~/.ssh/config` 文件（Windows: `C:\Users\<用户名>\.ssh\config`）：

```
Host region-42.seetacloud.com
    HostName region-42.seetacloud.com
    Port 10105
    User root
    ServerAliveInterval 60
    ServerAliveCountMax 3
    TCPKeepAlive yes
    ForwardAgent yes
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
```

### 步骤6：重新连接
1. 关闭所有Cursor窗口
2. 重新打开Cursor
3. 使用 `Remote-SSH: Connect to Host` 连接
4. 选择 `region-42.seetacloud.com`

## 🔍 如果问题仍然存在

### 选项A：检查远程SSH服务器配置
连接到服务器后，检查SSH配置：
```bash
sudo cat /etc/ssh/sshd_config | grep -E "AllowTcpForwarding|GatewayPorts|PermitTunnel"
```

确保包含：
```
AllowTcpForwarding yes
GatewayPorts no
```

如果被禁用，需要联系服务器管理员修改。

### 选项B：使用诊断脚本
运行诊断脚本检查连接：
```bash
bash ssh_diagnostic.sh
```

### 选项C：降级或使用替代方案
1. **使用SSH终端**：虽然multiplex失败，但可以通过SSH终端手动操作
2. **使用SFTP**：通过SFTP进行文件传输
3. **联系支持**：如果以上方法都无效，可能需要联系Cursor支持团队

## 📋 检查清单

- [ ] Cursor已更新到最新版本
- [ ] Remote SSH扩展已更新
- [ ] 已清理本地连接缓存
- [ ] 已清理远程服务器临时文件
- [ ] SSH配置文件已正确设置
- [ ] 远程SSH服务器允许端口转发
- [ ] 防火墙未阻止连接
- [ ] 网络连接正常

## 🆘 获取帮助

如果问题持续存在，请提供以下信息：
1. Cursor版本号
2. Remote SSH扩展版本
3. 完整的错误日志
4. 操作系统版本
5. SSH服务器配置（如果可访问）

## 📝 相关文档

- 详细分析：`SSH_CONNECTION_ERROR_ANALYSIS.md`
- 诊断脚本：`ssh_diagnostic.sh`
