#!/bin/bash

# SSH连接诊断脚本
# 用于诊断Cursor Remote SSH连接问题

echo "=========================================="
echo "SSH连接诊断工具"
echo "=========================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查SSH配置
echo -e "${YELLOW}[1] 检查SSH配置${NC}"
if [ -f ~/.ssh/config ]; then
    echo "✓ SSH配置文件存在: ~/.ssh/config"
    echo "相关配置:"
    grep -A 10 "region-42.seetacloud.com\|Host \*" ~/.ssh/config || echo "未找到相关配置"
else
    echo -e "${RED}✗ SSH配置文件不存在${NC}"
fi
echo ""

# 检查SSH密钥
echo -e "${YELLOW}[2] 检查SSH密钥${NC}"
if [ -f ~/.ssh/id_rsa ] || [ -f ~/.ssh/id_ed25519 ] || [ -f ~/.ssh/id_ecdsa ]; then
    echo "✓ SSH密钥文件存在"
    ls -la ~/.ssh/id_* 2>/dev/null | grep -v ".pub"
else
    echo -e "${RED}✗ 未找到SSH密钥文件${NC}"
fi
echo ""

# 检查SSH连接
echo -e "${YELLOW}[3] 测试SSH连接${NC}"
echo "正在测试连接到 region-42.seetacloud.com:10105..."
timeout 5 ssh -p 10105 -o ConnectTimeout=5 -o StrictHostKeyChecking=no root@region-42.seetacloud.com "echo '连接成功'" 2>&1
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ SSH连接测试成功${NC}"
else
    echo -e "${RED}✗ SSH连接测试失败${NC}"
fi
echo ""

# 检查远程服务器SSH配置（如果能够连接）
echo -e "${YELLOW}[4] 检查远程服务器SSH配置${NC}"
ssh -p 10105 root@region-42.seetacloud.com "cat /etc/ssh/sshd_config 2>/dev/null | grep -E 'AllowTcpForwarding|GatewayPorts|PermitTunnel'" 2>/dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ 成功获取远程SSH配置${NC}"
else
    echo -e "${YELLOW}⚠ 无法获取远程SSH配置（可能需要手动检查）${NC}"
fi
echo ""

# 检查端口转发能力
echo -e "${YELLOW}[5] 测试端口转发能力${NC}"
echo "测试动态端口转发（SOCKS）..."
timeout 3 ssh -p 10105 -f -N -D 1080 root@region-42.seetacloud.com 2>&1
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ 动态端口转发测试成功${NC}"
    # 清理后台进程
    pkill -f "ssh.*-D 1080" 2>/dev/null
else
    echo -e "${RED}✗ 动态端口转发测试失败${NC}"
fi
echo ""

# 检查Cursor相关进程
echo -e "${YELLOW}[6] 检查Cursor相关进程${NC}"
ps aux | grep -i cursor | grep -v grep | head -5
echo ""

# 检查网络连接
echo -e "${YELLOW}[7] 检查网络连接${NC}"
echo "检查到 region-42.seetacloud.com 的网络连接..."
ping -c 3 region-42.seetacloud.com 2>&1 | head -5
echo ""

# 检查本地端口占用
echo -e "${YELLOW}[8] 检查本地端口占用${NC}"
echo "检查端口 3112, 3113, 45105 是否被占用:"
netstat -an 2>/dev/null | grep -E ":(3112|3113|45105)" || ss -an 2>/dev/null | grep -E ":(3112|3113|45105)" || echo "无法检查端口占用情况"
echo ""

# 总结
echo "=========================================="
echo "诊断完成"
echo "=========================================="
echo ""
echo "建议："
echo "1. 如果SSH连接失败，检查网络连接和SSH密钥"
echo "2. 如果端口转发失败，检查远程服务器SSH配置"
echo "3. 查看详细分析文档: SSH_CONNECTION_ERROR_ANALYSIS.md"
echo ""
