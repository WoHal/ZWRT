# SPDX-License-Identifier: GPL-2.0-only
#
# Star-net / Gibit H80G (China Unicom GPON ONU):
#  - ZX279127S / ZTE ZX279128S (ARMv7 Cortex-A9 @1 GHz), 256 MiB DDR3
#  - Toshiba TC58NVG1SHTAI0 256 MiB parallel NAND (Denali controller)
#  - 4 internal GE PHYs at MDIO 0x0a..0x0d, no Wi-Fi, no physical USB
#
# Stock U-Boot 2013.04 has loadaddr=0x44000000 and boots a legacy uImage from
# 0x440001e0.  For zero-risk validation only the initramfs ramboot image is
# produced: no sysupgrade.bin until Denali NAND + 4-port Ethernet are verified
# on real hardware and a persistent flash layout has been designed.

H80G_RAMBOOT_ADDR := 0x44000040

define Build/uImage-ramboot-h80g
	$(if $(UIMAGE_TIME),SOURCE_DATE_EPOCH="$(UIMAGE_TIME)") \
	mkimage -A $(LINUX_KARCH) -O linux -T kernel -C none \
		-a $(H80G_RAMBOOT_ADDR) -e $(H80G_RAMBOOT_ADDR) \
		-n '$(call toupper,$(LINUX_KARCH)) $(VERSION_DIST) Linux-$(LINUX_VERSION)' \
		-d $@ $@.new
	mv $@.new $@
endef

define Device/star_h80g
  DEVICE_VENDOR := Star-net
  DEVICE_MODEL := H80G
  DEVICE_DTS := zx279128s-star-h80g
  SUPPORTED_DEVICES := star,h80g zte,zx279128s
  KERNEL_NAME := zImage
  KERNEL_LOADADDR := 0x40008000
  KERNEL_ENTRY := 0x40008000
  KERNEL = kernel-bin | append-dtb | uImage none
  KERNEL_INITRAMFS = kernel-bin | append-dtb | uImage-ramboot-h80g
  KERNEL_INITRAMFS_SUFFIX := .uImage
  IMAGES :=
endef
TARGET_DEVICES += star_h80g
