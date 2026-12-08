# SK-D840N 固件源码仓库

Skyworth SK-D840N（ZX279133 GPON/XG-PON 光猫）定制固件源码，基于 ZWRT（fxfall/zwrt）上游。

## 分支说明

| 分支 | 内核 | 布局 | 说明 | 维护状态 |
|---|---|---|---|---|
| **main** | 7.3 | UBI / zxboot-ubi | 基于上游 fxfall 的 zwrt，针对光校准丢失增加了兜底（zte-core r24 live-guard + bugfix-3：内置已知良好 UX3361.ini、校准状态持久化、OPSD 极性修正） | 活跃维护 |
| **7.3-pon-max-jffs2** | 7.3 | jffs2 (241M) | 针对 huxiangjs/woodnaoly 的闪存 jffs2 布局，有 241M 大空间。光校准参考兜底。 | 活跃维护 |
| **6.18-no-pon** | 6.18 | - | 基于 6.18 内核，PON 功能不完善 | 不再维护 |

## main 分支（UBI 布局）

- **布局**：FIT kernel1 @ 0x2200000 + 196MiB 动态 UBI（squashfs + UBIFS overlay）
- **sysupgrade 原生可用**，可保留配置
- **PON 校准兜底**：
  - zte-core 1.3-r24：live BOSA 探测守卫，自载模块（MCU_MODE==0）不再被通用模板覆写 EEPROM
  - 内置已知良好 UX3361.ini（`/usr/share/zte-pon/calib/GN28L95_datas/UX3361.ini`），P1 优先级
  - 校准状态持久化到 `/etc/zte-pon-calib.state`（断电不丢）
  - OPSD 极性修正（LuCI 显示正确）
  - 逃生开关：`/etc/zte-pon-calib.use-backup` 恢复 backup 优先
- **root 密码**：`skd840n2026`（写入 /etc/passwd，dropbear 只读 passwd 不读 shadow）
- **wireguard**：已移除
- **prism/sing-box/homeproxy**：不编译进固件，打印 apk 单独安装

## 7.3-pon-max-jffs2 分支（jffs2 布局）

- **布局**：legacy uImage + bare dtb + jffs2（241M 大空间）
- **刷机方式**：uImage 内存试跑 → mtd write rootfs.jffs2 落盘
- **PON 校准兜底**：同 main 分支（zte-core r24 + bugfix-3 全量移植）
- **root 密码**：`skd840n2026`

## 编译方法

```bash
# 依赖：WSL2 + Ubuntu 22.04
cd <源码树>
cp feeds.conf.example feeds.conf  # 或自行配置 feeds
./scripts/feeds update -m
./scripts/feeds install -a
make defconfig
FORCE_UNSAFE_CONFIGURE=1 make -j4
```

产物：`bin/targets/zte/zx279133/immortalwrt-zte-zx279133-skyworth_sk-d840n-{initramfs.itb,squashfs-sysupgrade.bin}`

## 关键修改点

1. **PON 校准**（zte-core/src/pon_calibrate.c）：
   - 挂载顺序：usercfg（每台专用）优先于 wlan（通用模板）
   - INI/ASCII 候选路径 `*_datas_backup` 优先于 `*_datas`
   - live 守卫：自载模块跳过写入，内置 INI/opt-in 例外放行
2. **root 密码**（base-files/files/etc/passwd）：hash 写入 passwd，shadow 设为 `*`
3. **wireguard 移除**：target.mk DEFAULT_PACKAGES 去 wireguard，image Config.in 去 select
4. **dnsmasq-full**：替代 dnsmasq（SQM 分类 QUIC 需要）
5. **apk world 防删**：99-zte-apk-world uci-defaults 脚本
6. **rpcd ucode chmod 修复**：99-zte-apk-world 脚本内

## 打印功能（apk 单独安装）

打印 apk 包（227 个）在 main 分支编译产出但不进固件，通过 `apk add` 安装：
- cups 2.3.3（官方版）+ cups-zh 1（汉化）
- hplip 3.25.6（printing feed 完整版）
- ghostscript 10.08、gutenprint 5.3.5、foo2zjs、splix、brlaser、box86 等
- avahi（cups 自动发现，cups Makefile `--with-dnssd=no`，avahi 单独安装）

> 注意：printing feed 的 cups 2.4.20 源码有编译 bug（struct 成员不存在），回退到官方 cups 2.3.3 + cups-zh 汉化包。

## 刷机流程

### UBI 布局（main 分支）
1. initramfs.itb 内存试跑（TFTP → U-Boot bootm）
2. 验证 PON/USB/网络正常
3. `sysupgrade -n sysupgrade.bin` 落盘

### jffs2 布局（7.3-pon-max-jffs2 分支）
1. uImage 内存试跑（TFTP → U-Boot bootm）
2. 验证正常后 `mtd write rootfs.jffs2 rootfs`
3. 首次启动配置 PON/网络

## 硬件信息

- SoC：ZTE ZXIC ZX279133（dual Cortex-A53, 512MiB DDR）
- Flash：256MiB SPI-NAND（GigaDevice GD5F2GM7UExxG）
- 光模块：UX3361/UX3360/GN28L95/GN28L96/GN28L97 自适应
- 以太网：1x 2.5G RTL8226 + 3x 1G
- USB：Dual USB 3.1
- Wi-Fi：无（硬件未安装）

## 致谢

- 上游：fxfall/zwrt（ZWRT master）
- PON 工具：ZTE 官方 zte-pon-tools / zte-core
- 打印包：TW20022/openwrt-25-printing-packages
- jffs2 布局参考：huxiangjs / woodnaoly

> AI生成
