#!/bin/bash
# diy-part1.sh - 在 ./scripts/feeds update 之前执行（P3TERX Actions-OpenWrt 约定）
# 工作目录：ImmortalWrt 源码根目录
#
# Feed 来源（2026-12-23 查证，适配 ImmortalWrt 24.10）：
# 1. PassWall 官方：Openwrt-Passwall/openwrt-passwall-packages + openwrt-passwall，
#    官方 README 要求把这两行加到 feeds.conf.default 顶部（main 分支）。
#    旧的 xiaorouji/openwrt-passwall 已迁移到 Openwrt-Passwall 组织，不要再用旧地址。
# 2. SSR Plus+（小火箭 Plus）：fw876/helloworld，官方 README 的 feed 方式。
# 3. 不用 kenzok8 的 small / small-package：那两个源多年未跟进 24.10，
#    和官方 feeds 大量同名包冲突（golang、xray、mosdns 等），还要手动删冲突包，
#    在 24.10 上很容易编不过。上面两个官方源已经覆盖 ssr-plus + passwall 全部依赖。
#
# 顺序很重要：passwall 的两个 feed 插到文件最前面，helloworld 追加到最后。
# 两边有同名包（xray-core、chinadns-ng、dns2socks、microsocks、tcping 等），
# feeds install 时先出现的 feed 优先，所以同名核心统一用 passwall_packages 的版本，
# helloworld 只补它独有的 luci-app-ssr-plus、shadowsocksr-libev 等，避免重复定义。

set -e

# PassWall 官方双 feed，插到 feeds.conf.default 顶部
sed -i '1i src-git passwall_luci https://github.com/Openwrt-Passwall/openwrt-passwall.git;main' feeds.conf.default
sed -i '1i src-git passwall_packages https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git;main' feeds.conf.default

# SSR Plus+ 的 helloworld feed，追加到末尾
echo 'src-git helloworld https://github.com/fw876/helloworld.git' >> feeds.conf.default

echo "=== feeds.conf.default ==="
cat feeds.conf.default
