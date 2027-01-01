# DaWei AI M5 (RK3588S, 8GB LPDDR4X, eMMC + microSD)
# OEM 定制盒型：板上标签 M5_rk3588s_v21 / FS02402，原厂 compatible rk3588s-m5dw-lp4x-v20
# 适配记录见 Ki-rara/actions 仓库 boards/dawei-ai-m5.yml
#
# 特性：HDMI+DP 显示、GMAC 千兆、USB WiFi(RTW)、UART9 蓝牙、es8388 音频、
#       rknpu/rkmpp/mali(vendor) BSP 全量；loader 按键(saradc ch1)按住上电进 rockusb
# 串口：uart2/ttyFIQ0 1500000（板上未引出，仅供/loader 输出观察）

BOARDFAMILY="rk35xx"
BOARD_NAME="dawei ai m5"
BOARD_VENDOR="dawei"
BOARD_MAINTAINER="Ki-rara"
INTRODUCED="2026"

# 板支持的内核分支（框架 config-prepare 校验必填；本板仅 vendor=6.1 rkr7.2）
KERNEL_TARGET="vendor"

# --- 内核/U-Boot：走个人 fork 的适配分支，不侵入上游 ---
# 注意：family(rk35xx.conf/rockchip_vendor_common.inc) 在 board 之后加载且会
# 无条件覆盖 KERNELSOURCE/KERNELBRANCH/BOOTSOURCE/BOOTBRANCH，
# 故必须放在 post_family_config hook 里才能真正生效（框架官方机制）
function post_family_config__use_forked_kernel_and_uboot() {
	declare -g KERNELSOURCE="https://github.com/Ki-rara/linux-rockchip.git"
	declare -g KERNELBRANCH="branch:rk-6.1-rkr7.2-m5"
	declare -g BOOTSOURCE="https://github.com/Ki-rara/u-boot.git"
	declare -g BOOTBRANCH="branch:m5-adapt-v2024.10"
}

# BOOT_SOC 显式声明（BOOTCONFIG 名不含 rk<数字>，无法自动推导；
# 缺失会导致 BOOT_SCENARIO 匹配不到 rk3588 case → DDR/BL31 blob 与
# u-boot 打包路径全错）；BOOT_SCENARIO 与框架 rk3588 vendor 默认一致
BOOT_SOC="rk3588"
BOOT_SCENARIO="spl-blobs"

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
