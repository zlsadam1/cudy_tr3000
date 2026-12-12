# CUDY TR3000 V1 114M ImmortalWrt

## Version

```text
CUDY_TR3000_V1_114M_IM_MASTER:   tag immortalwrt master
CUDY_TR3000_V1_114M_IM_V25.12.2: tag immortalwrt v25.12.2
```

## Config

- Buildinfo: <https://github.com/zlsadam1/cudy_tr3000/releases/download/CUDY_TR3000_V1_114M_IM_MASTER/config.buildinfo>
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
luci-app-adguardhome      AdGuardHome（DNS 去广告，内置源码编译版）
luci-app-argon-config     argon 主题设置
luci-app-autoreboot       定时重启
luci-app-diskman          磁盘管理（含 btrfs / mdadm / lsblk 支持）
luci-app-filemanager      文件管理
luci-app-https-dns-proxy  DoH 客户端
luci-app-oaf              应用过滤（OpenAppFilter）
luci-app-passwall         透明代理（INCLUDE_SingBox + INCLUDE_NaiveProxy）
luci-app-trafficctl       流量控制（替代 eqosplus）
luci-app-uhttpd           Web 服务器设置
luci-app-upnp             UPnP IGD（miniupnpd-nftables）
luci-app-vlmcsd           KMS 激活服务
luci-theme-argon          默认主题
luci-proto-relay          中继
```

底层依赖：`adguardhome`、`kmod-oaf`、`qrencode`。

已从固件移除（不要再装回来）：`samba4`、`ttyd`、`natmapt`、`stuntman`、`WireGuard`、`AmneziaWG`、`ddns-scripts`、`cloudflared`、`hd-idle`、`socat`、`wolplus`、`pushbot`、`timewol`、`usb-printer`、`wifischedule`、`zsh`、`perl`。

`naiveproxy` 与 `sing-box` 的二进制由 workflow 从上游官方 release 下载后放进 `files/usr/bin` 覆盖（`naive` 额外做 UPX 压缩），版本号从 feeds 的 `PKG_VERSION` 解析，不跟随 feeds 编译结果。

## 未内置（需要时自行安装）

`luci-app-turboacc`（MT7981 的 PPE 硬件卸载主线和 immortalwrt 已内置，无需 turboacc）、`luci-app-nft-qos`、`luci-app-haproxy`。

## AdGuardHome 首次配置

`adguardhome` 默认监听 `53`，会与 `dnsmasq` 抢端口。首次进入页面二选一：

- 把 AdGuardHome 的 DNS 监听端口改成 `5353`，让 dnsmasq 转发到它；或
- 关掉 dnsmasq 的 DNS 服务，由 AdGuardHome 直接接管 53。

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

固件由 GitHub Actions 构建，两个 workflow：

- `build-openwrt-master.yml`：每日 19:00(UTC) 定时 + 手动，跟随 immortalwrt master
- `build-openwrt-v25.12.2.yml`：仅手动，跟随 tag `v25.12.2`

同一 tag 反复重建，release 会先清空旧资产再上传新固件（`removeArtifacts`）。

## Acknowledgments

- [OpenWrt](https://github.com/openwrt/openwrt)
- [ImmortalWrt](https://github.com/immortalwrt/immortalwrt)
- [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt)
- [HiGarfield/cachewrtbuild](https://github.com/HiGarfield/cachewrtbuild)

## License

[MIT](LICENSE)
