# CUDY TR3000 V1 114M ImmortalWrt

## Version

```text
CUDY_TR3000_V1_114M_IM_V25.12.2: tag immortalwrt v25.12.2
```

## Config

- Buildinfo: <https://github.com/zlsadam1/cudy_tr3000/releases/download/CUDY_TR3000_V1_114M_IM_V25.12.2/config.buildinfo>
- 配置文件: <https://raw.githubusercontent.com/zlsadam1/cudy_tr3000/refs/heads/main/OpenWrt-TR3000.config>

## 默认值

- 管理地址 `192.168.9.1`，密码 `password`
- 设备名 `Cudy_TR3000`，时区 `Asia/Shanghai`，软件源走中科大镜像
- 分区：`target/linux/mediatek/dts/mt7981b-cudy-tr3000-v1.dts` 里 `&ubi` 的 reg 从 `0x4000000`(64M) 扩到 `0x7200000`(114M)
- 默认主题 `luci-theme-argon`（bootstrap 已替换）
- root 登录 shell 为 `/bin/ash`（zsh 已移除）

## 硬件开关

自定义滑盖开关（Wi-Fi 开/关）：

```shell
vim /etc/hotplug.d/button/buttons
```

复位键：

```shell
# lt 2s：none
# 2s ~ 6s：reboot
# ge 6s：jfs2reset -y && reboot
vim /etc/rc.button/reset
```

## 内置插件

与 `OpenWrt-TR3000.config` 保持一致：

```text
luci-app-adblock-fast    DNS 层广告屏蔽（adblock-fast，用 dnsmasq 出规则）
luci-app-argon-config     argon 主题设置
luci-app-diskman          磁盘管理（含 btrfs / mdadm / lsblk 支持）
luci-app-filemanager      文件管理
luci-app-oaf              应用过滤（OpenAppFilter）
luci-app-passwall         透明代理（INCLUDE_Xray + INCLUDE_SingBox + INCLUDE_NaiveProxy + INCLUDE_Geoview）
luci-app-trafficctl       流量控制（替代 eqosplus）
luci-app-uhttpd           Web 服务器设置
luci-app-upnp             UPnP IGD（miniupnpd-nftables）
luci-app-vlmcsd           KMS 激活服务
luci-theme-argon          默认主题
luci-proto-relay          中继
```

底层依赖：`kmod-oaf`、`qrencode`、`adblock-fast`（纯 ucode 脚本，不额外跑进程，只是生成 dnsmasq 规则；配套的四个 GNU 工具 `gawk`、`grep`、`sed`、`coreutils-sort` 也一并装上了，否则 LuCI 会提示缺少推荐软件包）、`geoview`、`v2ray-geoip`、`v2ray-geosite`。

已从固件移除（不要再装回来）：`AdGuardHome`、`https-dns-proxy`、`autoreboot`（定时重启）、`samba4`、`ttyd`、`natmapt`、`stuntman`、`WireGuard`、`AmneziaWG`、`ddns-scripts`、`cloudflared`、`hd-idle`、`socat`、`wolplus`、`pushbot`、`timewol`、`usb-printer`、`wifischedule`、`zsh`、`perl`。

`naiveproxy`、`sing-box` 与 `xray` 的二进制由 workflow 从上游官方 release 下载后放进 `files/usr/bin` 覆盖（`naive`、`xray` 额外做 UPX 压缩），版本号从 feeds 的 `PKG_VERSION` 解析，不跟随 feeds 编译结果。其中 Xray 关掉了 feeds 源码编译（`INCLUDE_Xray` 与 `xray-core` 都设为 not set，二进制只由覆盖层提供）。

`geoview` 没有做预编译覆盖，仍是 feeds 源码编译（Go，依赖 `golang/host`）；Geo View 的数据由 `v2ray-geoip`/`v2ray-geosite` 提供，装入后 `/usr/share/v2ray/` 下约 27MB（geoip.dat 约 16MB、geosite.dat 约 11MB）。

## 未内置（需要时自行安装）

`luci-app-turboacc`（MT7981 的 PPE 硬件卸载主线和 immortalwrt 已内置，无需 turboacc）、`luci-app-nft-qos`、`luci-app-haproxy`。

## 流量分载与限速（MT7981）

内核已内置 MT7981 的 PPE 硬件卸载（`CONFIG_NET_MEDIATEK_SOC=y` → `mtk_ppe_offload`），fw4 通过 `flow_offloading_hw` 打开硬件分载，创建带 `flags offload` 的 flowtable 由驱动接管。

三个开关在 **LuCI → 防火墙 → 常规设置 → 流量分载**：

| 开关 | 默认 | 作用 |
|---|---|---|
| 软件流量分载 | 开 | fw4 建 flowtable，连接走软件转发加速 |
| 硬件流量分载 | 关 | PPE 做 IPv4 硬件 NAT（HNAPT），吞吐最高 |

**硬件卸载默认关闭**：被 PPE 接管的连接不再经过 netfilter，`passwall` 的 TPROXY 分流会漏掉这部分流量（表现为部分设备/应用不走上代理），NAT 类型也会退化成非 fullcone。需要极限吞吐、且不在意分流完整性时再勾选“硬件流量分载”。

fw4 在创建硬件 flowtable 失败时会自动降级为软件分载并打印 `Hardware flow offloading unavailable, falling back to software offloading`，不会导致网络不通。

`luci-app-trafficctl`（ifb 限速）与流量分载**不冲突**：被整形的流量走 ifb，不进 flowtable；未整形的流量照常卸载。

## Actions

固件由 GitHub Actions 构建，只有一个 workflow：

- `build-openwrt-v25.12.2.yml`：每 5 天 01:00(UTC)（北京 09:00）定时 + 手动，跟随 tag `v25.12.2`

同一 tag 反复重建，release 会先清空旧资产再上传新固件（`removeArtifacts`）。

## Acknowledgments

- [OpenWrt](https://github.com/openwrt/openwrt)
- [ImmortalWrt](https://github.com/immortalwrt/immortalwrt)
- [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt)
- [HiGarfield/cachewrtbuild](https://github.com/HiGarfield/cachewrtbuild)

## License

[MIT](LICENSE)
