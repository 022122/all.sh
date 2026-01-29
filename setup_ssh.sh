#!/bin/bash

# =================================================================
# 脚本名称: setup_ssh.sh
# 功能: 自动添加 GitHub 公钥, 开启 root 登录, 强制公钥登录, 关闭密码登录
# 作者: Kilo Code
# =================================================================

# 设置 GitHub 用户名 (用于获取公钥)
GH_USER="vineprkl"
# 是否修改随机 SSH 端口 (建议开启，范围 10000-60000)
RANDOM_PORT=true

set -e

# 确保以 root 权限运行
if [[ $EUID -ne 0 ]]; then
   echo "此脚本必须以 root 权限运行"
   exit 1
fi

echo "--- 正在初始化 SSH 安全配置 ---"

# 1. 安装必要工具
if ! command -v curl &> /dev/null; then
    echo "正在安装 curl..."
    if command -v apt-get &> /dev/null; then
        apt-get update &> /dev/null && apt-get install -y curl &> /dev/null
    elif command -v yum &> /dev/null; then
        yum install -y curl &> /dev/null
    fi
fi

# 2. 获取 GitHub 公钥并写入 root 的 authorized_keys
echo "正在从 GitHub 获取用户 ${GH_USER} 的公钥..."
mkdir -p /root/.ssh
chmod 700 /root/.ssh
curl -sL "https://github.com/${GH_USER}.keys" >> /root/.ssh/authorized_keys

# 去重并清理 authorized_keys
sort -u /root/.ssh/authorized_keys -o /root/.ssh/authorized_keys
chmod 600 /root/.ssh/authorized_keys
echo "公钥已成功添加到 /root/.ssh/authorized_keys"

# 3. 备份原始 SSH 配置
cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
echo "已备份原始配置到 /etc/ssh/sshd_config.bak"

# 4. 修改 SSH 配置文件
echo "正在优化 sshd_config 配置..."

# 设置 root 登录和认证方式
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
sed -i 's/^#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#\?ChallengeResponseAuthentication.*/ChallengeResponseAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#\?UsePAM.*/UsePAM no/' /etc/ssh/sshd_config

# 5. 处理 SSH 端口
NEW_PORT=22
if [ "$RANDOM_PORT" = true ]; then
    NEW_PORT=$((RANDOM % 50001 + 10000))
    echo "随机分配 SSH 端口: $NEW_PORT"
    sed -i "s/^#\?Port.*/Port $NEW_PORT/" /etc/ssh/sshd_config
else
    echo "保持默认 SSH 端口: 22"
fi

# 6. 检查配置文件语法
sshd -t
if [ $? -ne 0 ]; then
    echo "SSH 配置文件语法错误，正在还原备份..."
    cp /etc/ssh/sshd_config.bak /etc/ssh/sshd_config
    exit 1
fi

# 7. 重启 SSH 服务
systemctl restart ssh || systemctl restart sshd
echo "------------------------------------------------"
echo "SSH 配置已完成！"
echo "当前配置状态:"
echo "  - 用户: root"
echo "  - 端口: $NEW_PORT"
echo "  - 认证方式: 仅限公钥 (密码登录已关闭)"
echo "------------------------------------------------"
echo "!!! 请务必在【不关闭当前终端】的情况下，新开一个窗口测试是否能成功登录 !!!"
echo "!!! 如果你的 VPS 有防火墙(如 AWS/阿里云/腾讯云 安全组)，请务必放行 $NEW_PORT 端口 !!!"
echo "------------------------------------------------"