# DaWei AI M5 (RK3588S, 8GB LPDDR4X, eMMC + microSD)
# OEM 定制盒型：板上标签 M5_rk3588s_v21 / FS02402，原厂 compatible rk3588s-m5dw-lp4x-v20
# 适配记录见 Ki-rara/actions 仓库 boards/dawei-ai-m5.yml
#
# 特性：HDMI+DP 显示、GMAC 千兆、USB WiFi(RTW)、UART9 蓝牙、es8388 音频、
#       rknpu/rkmpp/mali(vendor) BSP 全量；loader 按键(saradc ch1)按住上电进 rockusb
# 串口：uart2/ttyFIQ0 1500000（板上未引出，仅供/loader 输出观察）

BOARDFAMILY="rk35xx"
BOARD_NAME="dawei ai m5"
BOARD_MAINTAINER="Ki-rara"

# --- 内核：vendor 6.1（走个人 fork 的适配分支，不侵入上游）---
KERNELSOURCE="https://github.com/Ki-rara/linux-rockchip.git"
KERNELBRANCH="branch:rk-6.1-rkr7.2-m5"

# --- U-Boot：rk35xx 家族指定的 Radxa 2024.10（走个人 fork 的适配分支）---
BOOTSOURCE="https://github.com/Ki-rara/u-boot.git"
BOOTBRANCH="branch:m5-adapt-v2024.10"
BOOTCONFIG="dawei_ai_m5_defconfig"
BOOT_FDT_FILE="rockchip/rk3588s-dawei-ai-m5.dtb"

SERIALCON="ttyFIQ0"

# --- 分区布局：双分区（独立 /boot 512MB ext4 + 根分区 ext4，不用 btrfs）---
BOOTSIZE=512
BOOTFS=ext4
ROOTFS_TYPE=ext4

# LPDDR4X 8GB + eMMC(8bit HS400es) + microSD
FIXED_IMAGE_SIZE="" # 使用默认（eMMC 根分区自动扩展）

# 镜像内只保留本板 DTB（vendor 树全量 dtb 裁剪）：
# 由 userpatches/customize-image.sh 在 chroot 阶段执行裁剪
#
# 内核/头文件/DTB 的 deb 包（linux-image/linux-headers/linux-dtb-*-rk35xx-vendor）
# 由 Armbian 框架默认产出至 output/debs/，build-armbian workflow 会一并发版
