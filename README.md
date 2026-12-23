# 小米 R3G ImmortalWrt 24.10 云编译

给小米路由器 3G（R3G，MT7621 / 256MB RAM / 128MB NAND）用 GitHub Actions
云编译 ImmortalWrt 24.10 固件，带小火箭 Plus（SSR Plus+）和 PassWall。

## 固件内容

| 项目 | 说明 |
|---|---|
| 源码 | immortalwrt/immortalwrt，分支 `openwrt-24.10` |
| 目标 | ramips/mt7621，`xiaomi_mi-router-3g` |
| 插件 | luci-app-ssr-plus（小火箭 Plus）、luci-app-passwall、luci-app-turboacc |
| 界面 | LuCI 中文 |
| 默认 IP | 192.168.5.1 |
| 默认账号 | root / password |
| 代理核心 | 只保留 Xray 一套，SingBox/Mihomo/Hysteria/NaiveProxy 已关（R3G 内存和闪存扛不住全家桶） |

> 注意：SSR Plus+ 和 PassWall 功能重叠，**只能同时开一个**，
> 两个一起开会抢透明代理和 DNS。装在一起只是方便切换，切换前先停用另一个。

## Feed 来源（为什么这么选）

- **PassWall**：官方 `Openwrt-Passwall/openwrt-passwall-packages` +
  `Openwrt-Passwall/openwrt-passwall`（main 分支），按官方 README 插到
  `feeds.conf.default` 顶部。旧地址 `xiaorouji/openwrt-passwall` 已迁移，不要再用。
- **SSR Plus+**：`fw876/helloworld` 官方 feed。
- **不用 kenzok8 的 small / small-package**：多年未跟进 24.10，
  与官方 feeds 大量同名包冲突，还要手动删冲突包，24.10 上很容易编不过。
- 两边同名核心（xray-core、chinadns-ng 等）统一用 passwall_packages 的版本：
  passwall feed 在文件前面、helloworld 在后面，feeds install 时先出现的优先。
- **TurboACC**：ImmortalWrt luci feed 一般自带；`diy-part2.sh` 里有兜底，
  找不到就克隆 `chenmozhijin/turboacc`（明确支持 24.10 / firewall4）。

## 仓库文件

- `.config` — 最小配置：目标设备 + 插件选择，其余依赖 `make defconfig` 自动补
- `diy-part1.sh` — feeds update 前执行，加 passwall / helloworld feed
- `diy-part2.sh` — feeds install 后执行，改默认 IP、密码、中文，TurboACC 兜底
- `build.yml` — GitHub Actions workflow，**使用时放到 `.github/workflows/build.yml`**

## 使用方法

1. 在 GitHub 新建仓库，把上面 4 个文件放进去（`build.yml` 放到 `.github/workflows/` 下）。
2. 仓库 Settings → Actions → General → Workflow permissions 选
   **Read and write permissions**。
3. Actions 页面选 **Build R3G ImmortalWrt 24.10** → Run workflow。
   改 `.config` / diy 脚本推送后也会自动触发。
4. 编译约 1.5–3 小时，完成后在运行记录底部 Artifacts 下载固件包。
5. workflow 里有校验：ssr-plus / passwall / turboacc 任一没选进固件会直接失败，
   不会编出一份缺插件的固件。

## 刷机（已有 Breed）

产物里 R3G 相关文件：

- `...-xiaomi_mi-router-3g-squashfs-kernel1.bin`
- `...-xiaomi_mi-router-3g-squashfs-rootfs0.bin`
- `...-xiaomi_mi-router-3g-squashfs-sysupgrade.bin`（已是 OpenWrt 时后台升级用）

Breed 刷入：进 Breed（192.168.1.1）→ 先备份 EEPROM →
固件更新选 OpenWrt 布局，kernel1 / rootfs0 分别选对应文件 → 执行。
刷完后台 http://192.168.5.1 ，root / password，进去先改密码、设 Wi-Fi，
再到 SSR Plus+ 或 PassWall 里加订阅（只开一个）。

刷机全程不要断电。Breed 在，刷坏了也能重刷。

## 已知风险

- helloworld / passwall 的 main 分支是滚动更新，偶尔会要求更新的 golang
  或改依赖名，导致某次编译失败；失败时看 Actions 日志最后的报错，
  多数是上游临时问题，过几天重跑或固定 feed 提交即可。
- `.config` 里插件的 INCLUDE 开关名按当前上游 Makefile 写的，
  上游改名时开关会失效（defconfig 静默丢弃），核心选择以 Xray 为准不受影响。
- 固件体积接近 R3G 上限时编译会报 image too big，那就再关掉
  Trojan 等用不上的协议开关。
