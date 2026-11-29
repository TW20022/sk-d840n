# OpenWrt 侧 7.3 融合改动（patch）

主仓 `7.3-fused` 分支的 OpenWrt 改动以 patch 形式保存于此。
openwrt 目录是独立仓库（origin `cnjn/ImmortalWrt`），无法随主仓分支推送。

## 基线

- 仓库：`https://github.com/cnjn/ImmortalWrt.git`
- 基线 commit：`1b50aaf`（Merge pull request #2 from fxfall/codex/sr1010-cpufreq-upstream）

## 应用方法

```bash
git clone https://github.com/cnjn/ImmortalWrt.git openwrt
cd openwrt
git checkout 1b50aaf
git apply /path/to/patches/openwrt-73/0001-tracked-73.patch
git apply /path/to/patches/openwrt-73/0002-newfiles-73.patch
```

## patch 内容

**0001-tracked-73.patch**（7 个 tracked 修改）
- `include/image.mk`：删除 vanilla 7.3 dtc 不认的 `-Wno-graph_child_address`
- `target/linux/zte/Makefile`：`KERNEL_PATCHVER:=7.3`、jffs2 FEATURES
- `target/linux/zte/image/Makefile`：flash uImage/sysupgrade 契约
- `package/kernel/linux/modules/crypto.mk`：7.3 kmod 名称适配
- `target/linux/zte/zx279133/target.mk`：target 描述
- `target/linux/zte/zx279133/config-6.18`：6.18 归档
- `configs/zte_zx279133_sr1010_initramfs.config`：原生 WiFi 包

**0002-newfiles-73.patch**（新文件）
- `target/linux/generic/kernel-7.3`（内核版本/hash）
- `target/linux/zte/patches-7.3/`（39 个内核补丁）
- `target/linux/zte/zx279133/config-7.3`（6065 行，含原生 WiFi pin）
- base-files：sk-bridge/sk-nat init.d、uci-defaults、leds.sh、platform.sh、sk-nat-owned.uc、authorized_keys（公钥，注释已脱敏）
- `package/network/config/firewall4/sk-patches/`（4 个 fw4 补丁）
- `package/utils/sk-layout-check/`（升级布局检查工具）

## 明确排除

- 20 个非 zte target 的 `config-6.12` CMDLINE 批量修改（早期 sed 噪音，会污染无关平台）
- 各备份文件（`*.pre-*`、`*.bak`、`*backup*`）
- `openwrt/.config`（含本机绝对路径；如需复现配置请手动设置 `EXTERNAL_KERNEL_TREE` 指向外置 7.3 内核树）

## 配套

内核树、overlay、PON 包、构建脚本均在主仓分支本体中。
