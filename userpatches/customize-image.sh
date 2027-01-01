#!/bin/bash
#
# dawei-ai-m5 镜像定制（Armbian 官方 chroot 定制点，打包前执行）
# 详见 armbian/build 文档：userpatches/customize-image.sh
#
# 目标：
#   1. /boot/dtb/rockchip 只保留本板 DTB（裁掉 vendor 树全量 dtb）
#   2. /boot 独立分区（BOOTSIZE=512/BOOTFS=ext4，由 csc 配置，此处无需处理）
#   3. 根分区文件系统 ext4（csc: ROOTFS_TYPE=ext4，不用 btrfs）

set -e

BOARD_DTB="rk3588s-dawei-ai-m5.dtb"
DTB_DIR="/boot/dtb/rockchip"

if [ -d "$DTB_DIR" ]; then
	echo "[customize-image] 裁剪 $DTB_DIR，仅保留 $BOARD_DTB"
	# 保留本板 dtb；dtbo overlay 目录保留（按需加载）
	find "$DTB_DIR" -maxdepth 1 -name '*.dtb' ! -name "$BOARD_DTB" -delete
	ls -lh "$DTB_DIR" | head -20
fi

# 同样裁剪内核包安装到 /usr/lib 的全量 dtb（减小 rootfs 占用）
for kdir in /usr/lib/linux-image-*; do
	if [ -d "$kdir/rockchip" ]; then
		echo "[customize-image] 裁剪 $kdir/rockchip"
		find "$kdir/rockchip" -maxdepth 1 -name '*.dtb' ! -name "$BOARD_DTB" -delete || true
	fi
done

echo "[customize-image] 完成"
