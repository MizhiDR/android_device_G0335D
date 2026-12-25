# Copyright (C) 2016 The CyanogenMod Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

DEVICE_PATH := device/gree/g0335d
PLATFORM_PATH := $(DEVICE_PATH)

TARGET_OTA_ASSERT_DEVICE := G0335D,g0335d

TARGET_SPECIFIC_HEADER_PATH := $(DEVICE_PATH)/include
# 8.6 的用户态 HAL（audio/media/display）需要 LA.UM.8.6 那套 uapi，而 GREE 这颗
# 3.18.71 内核没带 qcom 后续的 backport（没有 snd_codec.flags、
# VDEC_YUV_FORMAT_NV12_TP10_UBWC、MSM_VIDC_TRANSFER_HLG 等）。这里把 op3 17.1
# 内核（同为 3.18 + LA.UM.8.6）的 headers_install 产物放在构建树顶层，让
# TARGET_KERNEL_HEADERS 指过去——它排在 bionic/libc/kernel/uapi 之前。
# 注意：只影响编译期头文件；真跑到的 ioctl/格式若内核不认，仍会被内核拒掉。
TARGET_KERNEL_HEADERS := gree-kernel-headers

# 17.1 的 caf display(8.6) 走 gralloc1：置 true 后 libcopybit 不再定义
# copybit.msm8996，hwc2 也不再去链 legacy 的 libmemalloc。
TARGET_USES_GRALLOC1 := true

# 17.1 禁止再用 android_filesystem_config.h，改用 fs_config 文本描述
TARGET_FS_CONFIG_GEN := $(DEVICE_PATH)/config.fs

# 设备树里 gps / data-ipa-cfg-mgr 等老模块仍带 LOCAL_MODULE_TAGS := eng/debug，
# 10 默认直接报错；用官方兼容开关降级成 warning。
BUILD_BROKEN_ENG_DEBUG_TAGS := true

BOARD_VENDOR := gree

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := msm8996
TARGET_NO_BOOTLOADER := true

# Platform
TARGET_BOARD_PLATFORM := msm8996
TARGET_BOARD_PLATFORM_GPU := qcom-adreno530

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := kryo

TARGET_2ND_ARCH := arm
# Android 10 requires ARMv8 for the 32-bit secondary arch (armv7-a is rejected
# by build/make/core/combo/TARGET_linux-arm.mk).
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a53

ENABLE_CPUSETS := true
TARGET_USES_64_BIT_BINDER := true

# Kernel
BOARD_KERNEL_CMDLINE := console=ttyHSL0,115200,n8 androidboot.console=ttyHSL0 androidboot.hardware=qcom user_debug=31 msm_rtb.filter=0x237 ehci-hcd.park=3 lpm_levels.sleep_disabled=1 cma=32M@0-0xffffffff androidboot.selinux=enforcing mdss_mdp.panel=1:dsi:0:qcom,mdss_dsi_ft8716_8080p_video:1:none:cfg:single_dsi
BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_RAMDISK_OFFSET := 0x01000000
BOARD_KERNEL_IMAGE_NAME := Image.gz-dtb
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
TARGET_KERNEL_SOURCE := kernel/gree/msm8996
TARGET_KERNEL_CONFIG := g0335d_defconfig
# 17.1 树里不生成 boot.img：boot 一直是手工组装（Image.gz + 124 颗裸 FDT，
# 见 12-09 日志），build 系统拼出来的 boot.img 不能刷。
# 但 TARGET_KERNEL_SOURCE 必须留着——Lineage 的 soong 插件
# generated_kernel_includes 要对它跑 `make headers_install`，audio HAL 依赖
# 生成的 usr/include。kernel/gree/msm8996 是指向 15.1 内核树的符号链接，
# 本树只取它的头文件，不编内核（TARGET_NO_KERNEL 关掉整个 kernel.mk）。
TARGET_NO_KERNEL := true
# 注意：不要再设 TARGET_PREBUILT_KERNEL。BoardConfigKernel.mk 里有
#   ifneq ($(TARGET_PREBUILT_KERNEL),)  TARGET_KERNEL_SOURCE :=  endif
# 一旦设了，上面的头文件路径会被清空，headers_install 直接失败。

# QCOM hardware
BOARD_USES_QCOM_HARDWARE := true

# ANT+
BOARD_ANT_WIRELESS_DEVICE := "qualcomm-uart"

# Audio
AUDIO_FEATURE_ENABLED_ACDB_LICENSE := true
AUDIO_FEATURE_ENABLED_ALAC_OFFLOAD := true
AUDIO_FEATURE_ENABLED_ANC_HEADSET := true
AUDIO_FEATURE_ENABLED_AUDIOSPHERE := true
AUDIO_FEATURE_ENABLED_COMPRESS_VOIP := true
AUDIO_FEATURE_ENABLED_DEV_ARBI := true
AUDIO_FEATURE_ENABLED_EXTN_FORMATS := true
AUDIO_FEATURE_ENABLED_FLAC_OFFLOAD := true
AUDIO_FEATURE_ENABLED_FLUENCE := true
AUDIO_FEATURE_ENABLED_FM_POWER_OPT := true
AUDIO_FEATURE_ENABLED_HFP := true
AUDIO_FEATURE_ENABLED_KPI_OPTIMIZE := true
AUDIO_FEATURE_ENABLED_MULTI_VOICE_SESSIONS := true
AUDIO_FEATURE_ENABLED_NT_PAUSE_TIMEOUT := true
AUDIO_FEATURE_ENABLED_PCM_OFFLOAD := true
AUDIO_FEATURE_ENABLED_PCM_OFFLOAD_24 := true
AUDIO_FEATURE_ENABLED_PROXY_DEVICE := true
AUDIO_USE_LL_AS_PRIMARY_OUTPUT := true
BOARD_SUPPORTS_SOUND_TRIGGER := false
BOARD_USES_ALSA_AUDIO := true
USE_CUSTOM_AUDIO_POLICY := 1
# 10 起 AudioPolicyManager 彻底删掉 legacy .conf 支持
# （AudioPolicyManager.cpp:4305 直接 #error），必须走 XML。
USE_XML_AUDIO_POLICY_CONF := 1

# Bluetooth
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := $(DEVICE_PATH)/bluetooth
BOARD_HAS_QCA_BT_ROME := true
BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_BLUETOOTH_QCOM := true
QCOM_BT_USE_BTNV := true
QCOM_BT_USE_SMD_TTY := true

# Camera
BOARD_QTI_CAMERA_32BIT_ONLY := true
USE_DEVICE_SPECIFIC_CAMERA := true
TARGET_HAS_LEGACY_CAMERA_HAL1 := false

# Charger
BOARD_CHARGER_ENABLE_SUSPEND := true
BOARD_CHARGER_DISABLE_INIT_BLANK := true

# CM/Lineage hardware
# hardware/cyanogen/cmhw was dropped in 16.0; 17.1 provides the same hooks from
# hardware/lineage (android.hardware.lineage@1.0), so no BOARD_HARDWARE_CLASS.

# Crypto
TARGET_HW_DISK_ENCRYPTION := true

# Display
BOARD_USES_ADRENO := true
TARGET_CONTINUOUS_SPLASH_ENABLED := true
TARGET_USES_C2D_COMPOSITION := true
TARGET_USES_ION := true
TARGET_USES_OVERLAY := true
USE_OPENGL_RENDERER := true
MAX_EGL_CACHE_KEY_SIZE := 12*1024
MAX_EGL_CACHE_SIZE := 2048*1024
OVERRIDE_RS_DRIVER := libRSDriver_adreno.so
MAX_VIRTUAL_DISPLAY_DIMENSION := 4096
TARGET_FORCE_HWC_FOR_VIRTUAL_DISPLAYS := true
VSYNC_EVENT_PHASE_OFFSET_NS := 2000000
SF_VSYNC_EVENT_PHASE_OFFSET_NS := 6000000

# FM
TARGET_QCOM_NO_FM_FIRMWARE := true

# GPS
TARGET_NO_RPC := true
USE_DEVICE_SPECIFIC_GPS := true

# Init
ifneq ($(filter omni_g0335d twrp_g0335d,$(TARGET_PRODUCT)),)
# TWRP provides its own init; no vendor init module is needed.
else
TARGET_INIT_VENDOR_LIB := //$(DEVICE_PATH):libinit_g0335d
TARGET_RECOVERY_DEVICE_MODULES := libinit_g0335d
endif
TARGET_PLATFORM_DEVICE_BASE := /devices/soc/

# Keystore
TARGET_PROVIDES_KEYMASTER := true

# Lights
TARGET_PROVIDES_LIBLIGHT := true

# NFC
# Hardware not present (stock system has no NFC HAL); disabled
# BOARD_NFC_CHIPSET := pn547
# TARGET_USES_NQ_NFC := true

# Partitions (measured on G0335D / G3S)
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_CACHEIMAGE_PARTITION_SIZE := 268435456
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 99614720
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 3221225472
BOARD_USERDATAIMAGE_PARTITION_SIZE := 59212771328
BOARD_FLASH_BLOCK_SIZE := 262144

# --- Project Treble: 独立 vendor 分区（2026-12-12 加入）---
# GPT 已在 sde 尾部空档划出 vendor 分区（LBA 879664..1010735，512MiB）。
# TARGET_COPY_OUT_VENDOR := vendor 会让 board_config.mk 自动置
# BOARD_USES_VENDORIMAGE := true，vendor 模块改投 $(PRODUCT_OUT)/vendor。
# 注意：预编译 blob 内写死了 /system/vendor/... 绝对路径，靠 system 镜像里的
# 兼容软链 /system/vendor -> /vendor 兜住，因此 device tree 里原有的
# /system/vendor 引用一律不改。
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_PARTITION_SIZE := 536870912
TARGET_COPY_OUT_VENDOR := vendor


# QCOM Power
TARGET_POWERHAL_VARIANT := qcom

# RIL
TARGET_RIL_VARIANT := caf

# Recovery
ifneq ($(filter omni_g0335d twrp_g0335d,$(TARGET_PRODUCT)),)
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/twrp.fstab
else
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.qcom
TARGET_RELEASETOOLS_EXTENSIONS := device/qcom/common
endif
BOARD_HAS_LARGE_FILESYSTEM := true
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"

# TWRP / recovery flags (used when building omni_g0335d)
TW_THEME := portrait_hdpi
TW_SCREEN_BLANK_ON_BOOT := true
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_FBE := false
TW_BRIGHTNESS_PATH := /sys/class/leds/lcd-backlight/brightness
TW_MAX_BRIGHTNESS := 255
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_NO_USB_STORAGE := true
RECOVERY_SDCARD_ON_DATA := true
BOARD_HAS_NO_REAL_SDCARD := true
TW_DEVICE_VERSION := G0335D
TW_DEVICE_NAME := G0335D

# SELinux
# msm8996 (3.18, non-GKI) uses the legacy user-mode sepolicy branch on 17.1.
-include device/qcom/sepolicy-legacy-um/sepolicy.mk
BOARD_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy

# Sensors
USE_SENSOR_MULTI_HAL := true

# FM
BOARD_HAVE_QCOM_FM := true

# Timeservice
BOARD_USES_QC_TIME_SERVICES := true

# Wifi
BOARD_HAS_QCOM_WLAN := true
BOARD_HAS_QCOM_WLAN_SDK := true
BOARD_WLAN_DEVICE := qcwcn
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_DRIVER_FW_PATH_AP := "ap"
WIFI_DRIVER_FW_PATH_STA := "sta"
WIFI_DRIVER_FW_PATH_P2P := "p2p"
# 20261225: WLAN 驱动改为内核内置（CONFIG_QCA_CLD_WLAN=y），不再有 wlan.ko 模块。
# 不定义 WIFI_DRIVER_MODULE_PATH/NAME，libwifi-hal 编译走无模块分支（wifi_load_driver 直接成功）。
WPA_SUPPLICANT_VERSION := VER_0_8_X

# Proprietary vendor makefile (generated by extract-files.sh)
-include vendor/gree/g0335d/BoardConfigVendor.mk

# SF must be built against HWC2: hwcomposer.msm8996.so is a pure HWC2 blob
# (sdm::HWCSession::*(hwc2_device*, ...) + GetFunction), it has no hwc_composer_device_1_t.
TARGET_USES_HWC2 := true

# ---- Project Treble 阶段 C：VNDK 目录 + vndk_lite 运行时 ------------------
# 为什么需要 BOARD_VNDK_VERSION：ld.config.vndk_lite.txt 的 sphal 命名空间
# 只从 /system/${LIB}/vndk-sp%VNDK_VER% 查找 VNDK-SP 库（libbase/libutils/
# libhidlbase/libhidltransport/libc++ 等）。不设 BOARD_VNDK_VERSION 时本树
# 根本不会生成 vndk-29/vndk-sp-29 目录，被 system 进程 dlopen 的图形
# SP-HAL（mapper@2.0-impl、gralloc）会解析失败 => 黑屏。
# 设 current 只为“编出目录”，PlatformVndkVersion()=29 决定目录后缀 -29。
BOARD_VNDK_VERSION := current
# 关键：保持 VNDK-lite 运行时。否则 _enforce_vndk_at_runtime=true，会安装
# 严格版 ld.config.txt，把 vendor 进程挡在 /system/lib 之外 —— 本机 8.1
# vendor blob 大量 NEEDED system 私有库（libandroid_runtime/libsqlite/
# libprotobuf/...），那是必然起不来的。
BOARD_VNDK_RUNTIME_DISABLE := true

# Force javac (disable jack) — jack server is unstable in this build env and
# breaks lineage-sdk modules (mv: cannot stat classes*.dex). LOS15.1 default
# ANDROID_COMPILE_WITH_JACK := true causes DEFAULT_JACK_ENABLED := full.
ANDROID_COMPILE_WITH_JACK := false

# Device-level resource overlay
# Needed: framework-res res/xml/config_webview_packages.xml must list a
# non-AOSP WebView provider (SystemImpl.java:146 counts only non-AOSP ones).
# 实际由 device.mk 的 DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay 提供；
# 这里再写一次会让 aapt2 对同一个 config.arsc.flat 定义两遍规则而报
# "overriding commands for target"。
# DEVICE_PACKAGE_OVERLAYS += device/gree/g0335d/overlay

# Shims
TARGET_LD_SHIM_LIBS := \
    /system/lib/hw/camera.msm8996.so|libshim_camera.so
