#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: OpenWrt-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#

# upgrade gcc11
# sudo apt-get update && sudo apt-get upgrade -y
# sudo apt-get install software-properties-common -y
# sudo add-apt-repository ppa:ubuntu-toolchain-r/test -y
# sudo apt-get update
# sudo apt-get install gcc-11 g++-11 -y
# sudo update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-11 60 --slave /usr/bin/g++ g++ /usr/bin/g++-11
# sudo update-alternatives --config gcc
# gcc --version

# 自定义函数
addFeeds(){
  if [ $# == 2 ];then
    echo src-git $1 $2 >> feeds.conf.default
  fi
}

function git_sparse_clone() {
  branch="$1" repourl="$2" && shift 2
  git clone --depth=1 -b $branch --single-branch --filter=blob:none --sparse $repourl
  repodir=$(echo $repourl | awk -F '/' '{print $(NF)}')
  cd $repodir && git sparse-checkout set $@
  mv -f $@ ../package
  cd .. && rm -rf $repodir
}

# 自定义软件包：luci-app-taoistfuchen（FakeHTTP + FakeSIP）已从固件移除（2026-12），
# 连同 package/custom 目录一起不再创建，需要时按下面原样恢复：
#   mkdir -p package/custom
#   rm -rf package/custom/fakehttp package/custom/luci-app-fakehttp package/custom/luci-app-taoistfuchen
#   git clone --depth=1 https://github.com/crackerfly/OpenWrt-TaoistFuchen.git /tmp/taoistfuchen
#   cp -rf /tmp/taoistfuchen/luci-app-taoistfuchen package/custom/
#   chmod 0755 package/custom/luci-app-taoistfuchen/root/etc/init.d/*
#             package/custom/luci-app-taoistfuchen/root/etc/hotplug.d/iface/99-taoistfuchen
#             package/custom/luci-app-taoistfuchen/root/etc/uci-defaults/99_taoistfuchen
#             package/custom/luci-app-taoistfuchen/root/usr/bin/fakehttp
#             package/custom/luci-app-taoistfuchen/root/usr/share/taoistfuchen/boot-delay-runner.sh
#             package/custom/luci-app-taoistfuchen/root/www/cgi-bin/taoistfuchen-upload
#   rm -rf /tmp/taoistfuchen


# top install
sed -i '1i\
src-git passwall_packages https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git;main\
src-git passwall_luci https://github.com/Openwrt-Passwall/openwrt-passwall.git;main' feeds.conf.default

sed -i '1i\
src-git amneziawg https://github.com/this-username-has-been-taken/amneziawg-openwrt.git;master' feeds.conf.default

echo "src-git trafficctl https://github.com/YusDyr/luci-app-trafficctl.git" >>feeds.conf.default
# turboacc
# curl -sSL https://raw.githubusercontent.com/mufeng05/turboacc/main/add_turboacc.sh -o add_turboacc.sh && bash add_turboacc.sh

# 应用过滤：配置里仍然启用 luci-app-oaf 和 kmod-oaf（OpenAppFilter 仓库提供的正是这两个包），
# 所以这个 clone 必须留。哪天把 oaf 也从配置里去掉，这里再一起删。
git clone -b v6.1.8  https://github.com/destan19/OpenAppFilter package/OpenAppFilter

# ---------------------------------------------------------------------------
# 以下功能已从固件移除，对应的 clone 一并删掉（2026-12），需要时按注释里的仓库地址恢复：
#   luci-app-poweroff      https://github.com/esirplayground/luci-app-poweroff
#   luci-app-timecontrol   https://github.com/sirpdboy/luci-app-timecontrol
#   luci-app-pushbot       https://github.com/zzsj0928/luci-app-pushbot
#   luci-app-socat         https://github.com/chenmozhijin/luci-app-socat
#   luci-app-wolplus       https://github.com/sundaqiang/openwrt-packages
#   luci-app-temp-status   https://github.com/gSpotx2f/luci-app-temp-status
#   luci-theme-aurora      https://github.com/eamonxg/luci-theme-aurora
#   luci-app-aurora-config https://github.com/eamonxg/luci-app-aurora-config
#
# 另外三个不需要 clone —— immortalwrt 自带 feeds 里就有：
#   luci-app-autoreboot / luci-app-diskman  -> immortalwrt/luci  applications/
#   vlmcsd / luci-app-vlmcsd                -> immortalwrt/packages  net/vlmcsd
# ---------------------------------------------------------------------------

# theme（默认主题 argon，仍然启用）
git_sparse_clone openwrt-25.12  https://github.com/sbwml/luci-theme-argon luci-theme-argon luci-app-argon-config

# natmapt / stuntman 已从固件移除（2026-12），clone 一并删掉，需要时从这里恢复：
#   package/stuntman          https://github.com/muink/openwrt-stuntman.git
#   package/luci-app-natmapt  https://github.com/muink/luci-app-natmapt.git
#   package/natmapt           https://github.com/muink/openwrt-natmapt.git
# 三个仓库都用 master 分支、--no-checkout 后手动 git checkout（原写法保留在 git 历史里）

# SMS tools
# git_sparse_clone master https://github.com/4IceG/luci-app-sms-tool luci-app-sms-tool sms-tool

# 
./scripts/feeds update -a
