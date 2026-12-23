#!/bin/bash
# diy-part2.sh - 在 ./scripts/feeds install 之后、make defconfig 之前执行
# 工作目录：ImmortalWrt 源码根目录
# 作用：默认 IP 192.168.5.1、root 密码 password、TurboACC 缺失时兜底

set -e

# ---- 默认 LAN IP 改为 192.168.5.1 ----
sed -i 's/192.168.1.1/192.168.5.1/g' package/base-files/files/bin/config_generate
echo "默认 IP 已改为 192.168.5.1"

# ---- root 默认密码 password + LuCI 默认中文 ----
# 用 uci-defaults 在首次开机时设置，比直接改 /etc/shadow 的哈希更可靠
mkdir -p files/etc/uci-defaults
cat > files/etc/uci-defaults/99-r3g-defaults <<'EOF'
#!/bin/sh
echo "root:password" | chpasswd
uci set luci.main.lang='zh_cn'
uci commit luci
exit 0
EOF
chmod +x files/etc/uci-defaults/99-r3g-defaults
echo "默认密码 password、LuCI 中文已写入 uci-defaults"

# ---- TurboACC 兜底 ----
# ImmortalWrt 24.10 的 luci feed 一般自带 luci-app-turboacc；
# 如果 feeds install 后没找到，就克隆 chenmozhijin/turboacc
# （该项目明确支持官方 OpenWrt 22.03/23.05/24.10 的 firewall4）。
if [ ! -e package/feeds/luci/luci-app-turboacc ] && [ ! -e package/turboacc ]; then
  echo "luci feed 里没有 luci-app-turboacc，克隆 chenmozhijin/turboacc 兜底"
  git clone --depth=1 https://github.com/chenmozhijin/turboacc.git package/turboacc
fi

# ---- 升级 Go 工具链 ----
# ImmortalWrt 24.10 自带 Go 1.23.12，但 passwall_packages 最新版的
# v2ray-plugin 要求 Go >= 1.26.11、xray-core 也已要求更高版本，
# 2026-12-23 首次编译即因此失败（go.mod requires go >= 1.26.11）。
# 用 kenzok8/golang 的 1.27 分支替换 feeds 里的 golang 包，
# package/feeds/packages/golang 是指向 feeds/packages/lang/golang 的软链，
# 换掉目录内容即可，不用重新 feeds install。
if [ -d feeds/packages/lang/golang ]; then
  echo "替换 golang 为 kenzok8/golang 1.27 分支（24.10 自带 1.23 太旧）"
  rm -rf feeds/packages/lang/golang
  git clone --depth=1 -b 1.27 https://github.com/kenzok8/golang.git feeds/packages/lang/golang
fi

# ---- 插件存在性检查，缺了就提前失败，别编两小时才发现 ----
for pkg in luci-app-ssr-plus luci-app-passwall; do
  if ! find package/feeds -maxdepth 3 -name "$pkg" | grep -q .; then
    echo "错误：feeds 里找不到 $pkg，请检查 diy-part1.sh 的 feed 地址"
    exit 1
  fi
done
echo "ssr-plus / passwall feed 检查通过"
