#!/bin/bash

# 确保以 root 权限运行
if [ "$EUID" -ne 0 ]; then
  echo "错误：请使用 sudo 或以 root 用户运行此脚本。"
  exit 1
fi

echo "开始卸载 ZeroTier One..."

# 1. 停止服务
echo "正在停止 zerotier-one 服务..."
if command -v systemctl >/dev/null 2>&1; then
    systemctl stop zerotier-one
    systemctl disable zerotier-one
elif command -v service >/dev/null 2>&1; then
    service zerotier-one stop
fi

# 2. 卸载软件包 (针对不同包管理器)
if command -v apt-get >/dev/null 2>&1; then
    echo "检测到 Debian/Ubuntu 系统，正在使用 apt 卸载..."
    apt-get remove --purge -y zerotier-one
    apt-get autoremove -y
elif command -v yum >/dev/null 2>&1; then
    echo "检测到 RHEL/CentOS 系统，正在使用 yum 卸载..."
    yum remove -y zerotier-one
elif command -v dnf >/dev/null 2>&1; then
    echo "检测到 Fedora 系统，正在使用 dnf 卸载..."
    dnf remove -y zerotier-one
elif command -v zypper >/dev/null 2>&1; then
    echo "检测到 openSUSE 系统，正在使用 zypper 卸载..."
    zypper remove -y zerotier-one
fi

# 3. 删除残留文件和配置
echo "正在清理残留文件..."
rm -rf /var/lib/zerotier-one
rm -rf /usr/sbin/zerotier-one
rm -rf /usr/bin/zerotier-cli
rm -rf /usr/bin/zerotier-idtool
rm -rf /etc/systemd/system/zerotier-one.service
rm -rf /etc/init.d/zerotier-one

# 4. 删除虚拟网卡 (如果还存在)
if command -v ip >/dev/null 2>&1; then
    interfaces=$(ip link show | grep -o 'zt[0-9a-z]*')
    for iface in $interfaces; do
        echo "正在删除接口 $iface..."
        ip link delete "$iface"
    done
fi

echo "ZeroTier 卸载完成！"