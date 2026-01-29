# All-in-One Shell Scripts (all.sh)

这是一个全能的 Shell 脚本集合，旨在简化各种系统管理任务。

## 脚本列表

### 网络工具
- **卸载 ZeroTier**: [uninstall_zerotier.sh](https://raw.githubusercontent.com/022122/all.sh/refs/heads/main/uninstall_zerotier.sh)
  - 功能：完全卸载 ZeroTier One 服务，清理配置文件和虚拟网卡。

## 使用方法
你可以通过 curl 直接运行脚本，或者克隆仓库后运行。

```bash
# 示例：运行卸载 ZeroTier 脚本
curl -sLS https://raw.githubusercontent.com/022122/all.sh/refs/heads/main/uninstall_zerotier.sh | sudo bash