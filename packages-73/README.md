# PON 用户态包(7.3-fused 分支)

这三个包是 SK-D840N 的 PON 用户态组件,源码全部来自 openwrt 独立仓库
(`cnjn/ImmortalWrt` fork)的工作区,在该仓库中均为 untracked,
因此不会随 openwrt 仓库推送,在此以源码形式纳入主仓分支以完整复现。

## 恢复到 openwrt 的路径

| 本目录 | openwrt 目标路径 |
|---|---|
| `libzxpon-omci/` | `package/libs/libzxpon-omci/` |
| `zxpond/`         | `package/utils/zxpond/` |
| `luci-app-sk-d840n-pon/` | `package/luci-app-sk-d840n-pon/` |

```bash
cp -a packages-73/libzxpon-omci      openwrt/package/libs/
cp -a packages-73/zxpond             openwrt/package/utils/
cp -a packages-73/luci-app-sk-d840n-pon openwrt/package/
```

## 启用 PON(默认关闭)

当前所有交付固件均为无 PON 模式,`.config` 中这三个包是 `is not set`。
需要 PON 功能时,在 openwrt 目录执行:

```bash
make menuconfig
# Network  →  libzxpon-omci
# Utilities →  zxpond
# LuCI → Applications → luci-app-sk-d840n-pon
```

或直接在 `.config` 写入:

```
CONFIG_PACKAGE_libzxpon-omci=y
CONFIG_PACKAGE_zxpond=y
CONFIG_PACKAGE_luci-app-sk-d840n-pon=y
```

注意:PON 内核侧驱动(`zx279133-pon.c`/`zxpon.c`/`omci.c`/`omci-wire.h`)
已在 `kernel-overlays-73/`,PON transport patch 在
`kernel-patches/7.3-local/140-sk-pon-omci-transport.patch`,随主仓分支一起提交。
